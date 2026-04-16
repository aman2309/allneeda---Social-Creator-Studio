const fs = require('fs');
const path = require('path');
const sharp = require('sharp');

const IMAGES_DIR = path.join(__dirname, '..', 'assets', 'images');
const MIN_SIZE_BYTES = 1024 * 1024; // 1MB
const IMAGE_QUALITY = 85;

let stats = {
  processed: 0,
  compressed: 0,
  skipped: 0,
  locked: [],
  originalSize: 0,
  compressedSize: 0
};

function formatBytes(bytes) {
  if (bytes === 0) return '0 Bytes';
  const k = 1024;
  const sizes = ['Bytes', 'KB', 'MB', 'GB'];
  const i = Math.floor(Math.log(bytes) / Math.log(k));
  return Math.round((bytes / Math.pow(k, i)) * 100) / 100 + ' ' + sizes[i];
}

function getAllImageFiles(dirPath, arrayOfFiles = []) {
  if (!fs.existsSync(dirPath)) {
    return arrayOfFiles;
  }
  
  const files = fs.readdirSync(dirPath);

  files.forEach(file => {
    const filePath = path.join(dirPath, file);
    if (fs.statSync(filePath).isDirectory()) {
      arrayOfFiles = getAllImageFiles(filePath, arrayOfFiles);
    } else {
      const ext = path.extname(file).toLowerCase();
      if (['.png', '.jpg', '.jpeg'].includes(ext)) {
        const size = fs.statSync(filePath).size;
        if (size >= MIN_SIZE_BYTES) {
          arrayOfFiles.push(filePath);
        }
      }
    }
  });

  return arrayOfFiles;
}

async function compressImageWithRetry(filePath, maxRetries = 3) {
  const relativePath = path.relative(IMAGES_DIR, filePath);
  
  for (let attempt = 1; attempt <= maxRetries; attempt++) {
    try {
      const originalSize = fs.statSync(filePath).size;
      const ext = path.extname(filePath).toLowerCase();
      const tempPath = filePath + '.tmp';

      stats.processed++;
      stats.originalSize += originalSize;

      let sharpInstance = sharp(filePath);

      if (ext === '.png') {
        await sharpInstance
          .png({ 
            quality: IMAGE_QUALITY, 
            compressionLevel: 9,
            adaptiveFiltering: true,
            palette: true
          })
          .toFile(tempPath);
      } else {
        await sharpInstance
          .jpeg({ 
            quality: IMAGE_QUALITY, 
            mozjpeg: true,
            progressive: true
          })
          .toFile(tempPath);
      }

      const newSize = fs.statSync(tempPath).size;

      if (newSize < originalSize && newSize > 0) {
        // Wait longer before replacing
        await new Promise(resolve => setTimeout(resolve, 500));
        
        try {
          // Try to replace
          fs.unlinkSync(filePath);
          fs.renameSync(tempPath, filePath);

          stats.compressed++;
          stats.compressedSize += newSize;

          const saved = originalSize - newSize;
          const savedPercent = ((saved / originalSize) * 100).toFixed(1);
          
          console.log(`✓ ${relativePath}`);
          console.log(`  ${formatBytes(originalSize)} → ${formatBytes(newSize)} (${savedPercent}% saved)`);
          
          return true;
        } catch (error) {
          // File is locked
          if (fs.existsSync(tempPath)) {
            fs.unlinkSync(tempPath);
          }
          
          if (attempt < maxRetries) {
            console.log(`⚠ ${relativePath} - Attempt ${attempt}/${maxRetries} failed, retrying...`);
            await new Promise(resolve => setTimeout(resolve, 1000 * attempt));
            continue;
          } else {
            stats.locked.push(relativePath);
            console.log(`⚠ ${relativePath} - File is locked after ${maxRetries} attempts`);
            return false;
          }
        }
      } else {
        if (fs.existsSync(tempPath)) {
          fs.unlinkSync(tempPath);
        }
        stats.skipped++;
        return false;
      }
    } catch (error) {
      if (error.code === 'EBUSY' || error.code === 'EPERM') {
        if (attempt < maxRetries) {
          console.log(`⚠ ${relativePath} - Attempt ${attempt}/${maxRetries} failed, retrying...`);
          await new Promise(resolve => setTimeout(resolve, 1000 * attempt));
          continue;
        } else {
          stats.locked.push(relativePath);
          console.log(`⚠ ${relativePath} - File is locked after ${maxRetries} attempts`);
          return false;
        }
      } else {
        console.error(`✗ ${relativePath}: ${error.message}`);
        return false;
      }
    }
  }
  
  return false;
}

async function main() {
  console.log('🗜️  Compressing Images (with retry logic)\n');
  console.log('='.repeat(60) + '\n');
  console.log('Waiting 2 seconds before starting...\n');
  await new Promise(resolve => setTimeout(resolve, 2000));

  const allFiles = getAllImageFiles(IMAGES_DIR);
  console.log(`Found ${allFiles.length} images larger than 1MB\n`);
  console.log('Starting compression...\n');

  for (const file of allFiles) {
    await compressImageWithRetry(file);
    await new Promise(resolve => setTimeout(resolve, 200));
  }

  console.log('\n' + '='.repeat(60));
  console.log('📊 Summary\n');
  console.log(`Processed: ${stats.processed}`);
  console.log(`Compressed: ${stats.compressed}`);
  console.log(`Skipped: ${stats.skipped}`);
  console.log(`Locked: ${stats.locked.length}\n`);

  if (stats.compressed > 0) {
    const totalSaved = stats.originalSize - stats.compressedSize;
    const totalPercent = ((totalSaved / stats.originalSize) * 100).toFixed(1);
    console.log(`Original: ${formatBytes(stats.originalSize)}`);
    console.log(`Compressed: ${formatBytes(stats.compressedSize)}`);
    console.log(`Saved: ${formatBytes(totalSaved)} (${totalPercent}%)\n`);
  }

  if (stats.locked.length > 0) {
    console.log(`⚠ Locked files (${stats.locked.length}):`);
    stats.locked.forEach(file => console.log(`   - ${file}`));
    console.log('\nClose any applications using these files and run the script again.');
  }

  console.log('='.repeat(60));
}

main().catch(error => {
  console.error('Fatal error:', error);
  process.exit(1);
});
