const fs = require('fs');
const path = require('path');
const sharp = require('sharp');

// Configuration
const IMAGES_DIR = path.join(__dirname, '..', 'assets', 'images');
const MIN_SIZE_MB = 1; // Only compress images larger than 1MB
const MIN_SIZE_BYTES = MIN_SIZE_MB * 1024 * 1024;
const IMAGE_QUALITY = 85; // 0-100 (higher = better quality, larger file)

// Statistics
let stats = {
  processed: 0,
  compressed: 0,
  skipped: 0,
  errors: 0,
  originalSize: 0,
  compressedSize: 0
};

// Format bytes to human readable
function formatBytes(bytes) {
  if (bytes === 0) return '0 Bytes';
  const k = 1024;
  const sizes = ['Bytes', 'KB', 'MB', 'GB'];
  const i = Math.floor(Math.log(bytes) / Math.log(k));
  return Math.round((bytes / Math.pow(k, i)) * 100) / 100 + ' ' + sizes[i];
}

// Get file size in bytes
function getFileSize(filePath) {
  try {
    return fs.statSync(filePath).size;
  } catch (e) {
    return 0;
  }
}

// Get all image files recursively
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
        arrayOfFiles.push(filePath);
      }
    }
  });

  return arrayOfFiles;
}

// Compress PNG/JPG images using sharp
async function compressImage(filePath) {
  try {
    const originalSize = getFileSize(filePath);
    
    // Skip if file is smaller than 1MB
    if (originalSize < MIN_SIZE_BYTES) {
      return { success: false, reason: 'too_small' };
    }

    const ext = path.extname(filePath).toLowerCase();
    const tempPath = filePath + '.tmp';

    stats.processed++;
    stats.originalSize += originalSize;

    let sharpInstance = sharp(filePath);

    if (ext === '.png') {
      // For PNG, use png compression with optimization
      await sharpInstance
        .png({ 
          quality: IMAGE_QUALITY, 
          compressionLevel: 9,
          adaptiveFiltering: true,
          palette: true
        })
        .toFile(tempPath);
    } else {
      // For JPG, use mozjpeg for better compression
      await sharpInstance
        .jpeg({ 
          quality: IMAGE_QUALITY, 
          mozjpeg: true,
          progressive: true
        })
        .toFile(tempPath);
    }

    const newSize = getFileSize(tempPath);

    if (newSize < originalSize && newSize > 0) {
      // Wait a bit before replacing to avoid file locks
      await new Promise(resolve => setTimeout(resolve, 100));
      
      // Replace original with compressed version
      try {
        fs.unlinkSync(filePath);
        fs.renameSync(tempPath, filePath);

        stats.compressed++;
        stats.compressedSize += newSize;

        const saved = originalSize - newSize;
        const savedPercent = ((saved / originalSize) * 100).toFixed(1);
        
        const relativePath = path.relative(IMAGES_DIR, filePath);
        console.log(`✓ ${relativePath}`);
        console.log(`  ${formatBytes(originalSize)} → ${formatBytes(newSize)} (${savedPercent}% saved, ${formatBytes(saved)} freed)`);
        
        return { success: true, saved, savedPercent };
      } catch (error) {
        // File might be locked, delete temp and retry later
        if (fs.existsSync(tempPath)) {
          fs.unlinkSync(tempPath);
        }
        throw error;
      }
    } else {
      // Compression didn't help or failed
      if (fs.existsSync(tempPath)) {
        fs.unlinkSync(tempPath);
      }
      stats.skipped++;
      return { success: false, reason: 'no_improvement' };
    }
  } catch (error) {
    stats.errors++;
    const relativePath = path.relative(IMAGES_DIR, filePath);
    if (error.code === 'EBUSY' || error.code === 'EPERM') {
      console.log(`⚠ ${relativePath} - File is locked, skipping for now`);
    } else {
      console.error(`✗ Error compressing ${relativePath}: ${error.message}`);
    }
    return { success: false, reason: 'error', error: error.message };
  }
}

// Main compression function
async function compressImages() {
  console.log('🗜️  Image Compression Tool (assets/images directory)\n');
  console.log('='.repeat(60) + '\n');

  // Check if sharp is available
  try {
    require.resolve('sharp');
  } catch (e) {
    console.log('❌ Error: sharp package not found!');
    console.log('Please run: npm install sharp');
    process.exit(1);
  }

  if (!fs.existsSync(IMAGES_DIR)) {
    console.log(`❌ Error: Directory not found: ${IMAGES_DIR}`);
    process.exit(1);
  }

  console.log('🔍 Scanning for images larger than 1MB...\n');
  const allFiles = getAllImageFiles(IMAGES_DIR);
  
  // Filter files larger than 1MB
  const largeFiles = allFiles.filter(file => {
    const size = getFileSize(file);
    return size >= MIN_SIZE_BYTES;
  });

  if (largeFiles.length === 0) {
    console.log('No images larger than 1MB found in assets/images directory.');
    return;
  }

  console.log(`Found ${largeFiles.length} images larger than 1MB\n`);
  console.log('🗜️  Starting compression...\n');

  for (const file of largeFiles) {
    await compressImage(file);
    // Small delay between files to avoid file system locks
    await new Promise(resolve => setTimeout(resolve, 50));
  }

  // Print summary
  console.log('\n' + '='.repeat(60));
  console.log('📊 Compression Summary\n');
  console.log(`Total images processed: ${stats.processed}`);
  console.log(`Successfully compressed: ${stats.compressed}`);
  console.log(`Skipped (no improvement): ${stats.skipped}`);
  console.log(`Errors/Locked: ${stats.errors}\n`);

  if (stats.compressed > 0) {
    const totalSaved = stats.originalSize - stats.compressedSize;
    const totalPercent = ((totalSaved / stats.originalSize) * 100).toFixed(1);
    
    console.log(`Original total size: ${formatBytes(stats.originalSize)}`);
    console.log(`Compressed total size: ${formatBytes(stats.compressedSize)}`);
    console.log(`Total space saved: ${formatBytes(totalSaved)} (${totalPercent}%)`);
  }

  console.log('='.repeat(60));
  console.log('\n✅ Compression complete!');
  
  if (stats.errors > 0) {
    console.log(`\n⚠ Note: ${stats.errors} file(s) could not be compressed (may be locked).`);
    console.log('Close any applications using these files and run the script again.');
  }
}

// Run the script
compressImages().catch(error => {
  console.error('Fatal error:', error);
  process.exit(1);
});
