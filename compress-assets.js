const fs = require('fs');
const path = require('path');
const { execSync } = require('child_process');

// Configuration
const ASSETS_DIR = path.join(__dirname, 'assets');
const BACKUP_DIR = path.join(__dirname, 'assets_backup');
const IMAGE_QUALITY = 80; // 0-100
const VIDEO_CRF = 28; // 0-51 (lower = better quality, larger file)

// Statistics
let stats = {
  images: { count: 0, originalSize: 0, compressedSize: 0 },
  videos: { count: 0, originalSize: 0, compressedSize: 0 },
  gifs: { count: 0, originalSize: 0, compressedSize: 0 },
  svgs: { count: 0, originalSize: 0, compressedSize: 0 }
};

// Check if required tools are installed
function checkDependencies() {
  console.log('🔍 Checking dependencies...\n');

  const deps = {
    sharp: false,
    svgo: false,
    ffmpeg: false,
    gifsicle: false
  };

  try {
    require.resolve('sharp');
    deps.sharp = true;
    console.log('✓ sharp installed');
  } catch (e) {
    console.log('✗ sharp not installed');
  }

  try {
    require.resolve('svgo');
    deps.svgo = true;
    console.log('✓ svgo installed');
  } catch (e) {
    console.log('✗ svgo not installed');
  }

  try {
    execSync('ffmpeg -version', { stdio: 'ignore' });
    deps.ffmpeg = true;
    console.log('✓ ffmpeg installed');
  } catch (e) {
    console.log('✗ ffmpeg not installed (optional for video compression)');
  }

  try {
    execSync('gifsicle --version', { stdio: 'ignore' });
    deps.gifsicle = true;
    console.log('✓ gifsicle installed');
  } catch (e) {
    console.log('✗ gifsicle not installed (optional for GIF compression)');
  }

  console.log('');
  return deps;
}

// Get file size in bytes
function getFileSize(filePath) {
  try {
    return fs.statSync(filePath).size;
  } catch (e) {
    return 0;
  }
}

// Format bytes to human readable
function formatBytes(bytes) {
  if (bytes === 0) return '0 Bytes';
  const k = 1024;
  const sizes = ['Bytes', 'KB', 'MB', 'GB'];
  const i = Math.floor(Math.log(bytes) / Math.log(k));
  return Math.round((bytes / Math.pow(k, i)) * 100) / 100 + ' ' + sizes[i];
}

// Get all files recursively
function getAllFiles(dirPath, arrayOfFiles = []) {
  const files = fs.readdirSync(dirPath);

  files.forEach(file => {
    const filePath = path.join(dirPath, file);
    if (fs.statSync(filePath).isDirectory()) {
      arrayOfFiles = getAllFiles(filePath, arrayOfFiles);
    } else {
      arrayOfFiles.push(filePath);
    }
  });

  return arrayOfFiles;
}

// Compress PNG/JPG images using sharp
async function compressImage(filePath, deps) {
  if (!deps.sharp) return false;

  const sharp = require('sharp');
  const ext = path.extname(filePath).toLowerCase();

  if (!['.png', '.jpg', '.jpeg'].includes(ext)) return false;

  try {
    const originalSize = getFileSize(filePath);
    const tempPath = filePath + '.tmp';

    if (ext === '.png') {
      await sharp(filePath)
        .png({ quality: IMAGE_QUALITY, compressionLevel: 9 })
        .toFile(tempPath);
    } else {
      await sharp(filePath)
        .jpeg({ quality: IMAGE_QUALITY, mozjpeg: true })
        .toFile(tempPath);
    }

    const newSize = getFileSize(tempPath);

    if (newSize < originalSize) {
      fs.unlinkSync(filePath);
      fs.renameSync(tempPath, filePath);

      stats.images.count++;
      stats.images.originalSize += originalSize;
      stats.images.compressedSize += newSize;

      const saved = ((originalSize - newSize) / originalSize * 100).toFixed(1);
      console.log(`✓ ${path.relative(ASSETS_DIR, filePath)}: ${formatBytes(originalSize)} → ${formatBytes(newSize)} (${saved}% saved)`);
      return true;
    } else {
      fs.unlinkSync(tempPath);
      console.log(`⊘ ${path.relative(ASSETS_DIR, filePath)}: Already optimized`);
      return false;
    }
  } catch (error) {
    console.error(`✗ Error compressing ${filePath}: ${error.message}`);
    return false;
  }
}

// Compress SVG using svgo
async function compressSVG(filePath, deps) {
  if (!deps.svgo) return false;

  const { optimize } = require('svgo');
  const ext = path.extname(filePath).toLowerCase();

  if (ext !== '.svg') return false;

  try {
    const originalSize = getFileSize(filePath);
    const svgContent = fs.readFileSync(filePath, 'utf8');

    const result = optimize(svgContent, {
      path: filePath,
      multipass: true
    });

    fs.writeFileSync(filePath, result.data);
    const newSize = getFileSize(filePath);

    stats.svgs.count++;
    stats.svgs.originalSize += originalSize;
    stats.svgs.compressedSize += newSize;

    const saved = ((originalSize - newSize) / originalSize * 100).toFixed(1);
    console.log(`✓ ${path.relative(ASSETS_DIR, filePath)}: ${formatBytes(originalSize)} → ${formatBytes(newSize)} (${saved}% saved)`);
    return true;
  } catch (error) {
    console.error(`✗ Error compressing ${filePath}: ${error.message}`);
    return false;
  }
}

// Compress GIF using gifsicle
function compressGIF(filePath, deps) {
  if (!deps.gifsicle) return false;

  const ext = path.extname(filePath).toLowerCase();
  if (ext !== '.gif') return false;

  try {
    const originalSize = getFileSize(filePath);
    const tempPath = filePath + '.tmp';

    execSync(`gifsicle -O3 "${filePath}" -o "${tempPath}"`, { stdio: 'ignore' });

    const newSize = getFileSize(tempPath);

    if (newSize < originalSize) {
      fs.unlinkSync(filePath);
      fs.renameSync(tempPath, filePath);

      stats.gifs.count++;
      stats.gifs.originalSize += originalSize;
      stats.gifs.compressedSize += newSize;

      const saved = ((originalSize - newSize) / originalSize * 100).toFixed(1);
      console.log(`✓ ${path.relative(ASSETS_DIR, filePath)}: ${formatBytes(originalSize)} → ${formatBytes(newSize)} (${saved}% saved)`);
      return true;
    } else {
      fs.unlinkSync(tempPath);
      console.log(`⊘ ${path.relative(ASSETS_DIR, filePath)}: Already optimized`);
      return false;
    }
  } catch (error) {
    console.error(`✗ Error compressing ${filePath}: ${error.message}`);
    return false;
  }
}

// Compress video using ffmpeg
function compressVideo(filePath, deps) {
  if (!deps.ffmpeg) return false;

  const ext = path.extname(filePath).toLowerCase();
  if (!['.mp4', '.mov', '.avi', '.mkv', '.webm'].includes(ext)) return false;

  try {
    const originalSize = getFileSize(filePath);
    const tempPath = filePath + '.tmp.mp4';

    console.log(`⏳ Compressing video: ${path.relative(ASSETS_DIR, filePath)}...`);

    execSync(
      `ffmpeg -i "${filePath}" -c:v libx264 -crf ${VIDEO_CRF} -preset slow -c:a aac -b:a 128k "${tempPath}" -y`,
      { stdio: 'ignore' }
    );

    const newSize = getFileSize(tempPath);

    if (newSize < originalSize && newSize > 0) {
      fs.unlinkSync(filePath);
      // Keep original extension or use .mp4
      const newPath = ext === '.mp4' ? filePath : filePath.replace(ext, '.mp4');
      fs.renameSync(tempPath, newPath);

      stats.videos.count++;
      stats.videos.originalSize += originalSize;
      stats.videos.compressedSize += newSize;

      const saved = ((originalSize - newSize) / originalSize * 100).toFixed(1);
      console.log(`✓ ${path.relative(ASSETS_DIR, filePath)}: ${formatBytes(originalSize)} → ${formatBytes(newSize)} (${saved}% saved)`);
      return true;
    } else {
      if (fs.existsSync(tempPath)) fs.unlinkSync(tempPath);
      console.log(`⊘ ${path.relative(ASSETS_DIR, filePath)}: Already optimized or compression failed`);
      return false;
    }
  } catch (error) {
    console.error(`✗ Error compressing ${filePath}: ${error.message}`);
    return false;
  }
}

// Create backup
function createBackup() {
  if (!fs.existsSync(BACKUP_DIR)) {
    console.log(`📦 Creating backup at ${BACKUP_DIR}...\n`);
    fs.mkdirSync(BACKUP_DIR, { recursive: true });

    // Copy assets to backup
    const copyRecursiveSync = (src, dest) => {
      if (fs.statSync(src).isDirectory()) {
        fs.mkdirSync(dest, { recursive: true });
        fs.readdirSync(src).forEach(item => {
          copyRecursiveSync(path.join(src, item), path.join(dest, item));
        });
      } else {
        fs.copyFileSync(src, dest);
      }
    };

    copyRecursiveSync(ASSETS_DIR, BACKUP_DIR);
    console.log('✓ Backup created\n');
  } else {
    console.log('ℹ Backup already exists, skipping...\n');
  }
}

// Main compression function
async function compressAssets() {
  console.log('🗜️  Asset Compression Tool\n');
  console.log('=' .repeat(50) + '\n');

  const deps = checkDependencies();

  if (!deps.sharp && !deps.svgo && !deps.ffmpeg && !deps.gifsicle) {
    console.log('\n❌ No compression tools available!');
    console.log('Please install at least one: npm install sharp svgo');
    process.exit(1);
  }

  // Create backup first
  createBackup();

  console.log('🔍 Scanning assets directory...\n');
  const allFiles = getAllFiles(ASSETS_DIR);

  console.log(`Found ${allFiles.length} files\n`);
  console.log('🗜️  Starting compression...\n');

  for (const file of allFiles) {
    const ext = path.extname(file).toLowerCase();

    if (['.png', '.jpg', '.jpeg'].includes(ext)) {
      await compressImage(file, deps);
    } else if (ext === '.svg') {
      await compressSVG(file, deps);
    } else if (ext === '.gif') {
      compressGIF(file, deps);
    } else if (['.mp4', '.mov', '.avi', '.mkv', '.webm'].includes(ext)) {
      compressVideo(file, deps);
    }
  }

  // Print summary
  console.log('\n' + '='.repeat(50));
  console.log('📊 Compression Summary\n');

  const printStats = (type, data) => {
    if (data.count > 0) {
      const saved = data.originalSize - data.compressedSize;
      const percent = ((saved / data.originalSize) * 100).toFixed(1);
      console.log(`${type}:`);
      console.log(`  Files: ${data.count}`);
      console.log(`  Original: ${formatBytes(data.originalSize)}`);
      console.log(`  Compressed: ${formatBytes(data.compressedSize)}`);
      console.log(`  Saved: ${formatBytes(saved)} (${percent}%)\n`);
    }
  };

  printStats('Images (PNG/JPG)', stats.images);
  printStats('SVG Icons', stats.svgs);
  printStats('GIFs', stats.gifs);
  printStats('Videos', stats.videos);

  const totalOriginal = stats.images.originalSize + stats.svgs.originalSize +
                        stats.gifs.originalSize + stats.videos.originalSize;
  const totalCompressed = stats.images.compressedSize + stats.svgs.compressedSize +
                          stats.gifs.compressedSize + stats.videos.compressedSize;
  const totalSaved = totalOriginal - totalCompressed;
  const totalPercent = totalOriginal > 0 ? ((totalSaved / totalOriginal) * 100).toFixed(1) : 0;

  console.log('='.repeat(50));
  console.log(`Total Saved: ${formatBytes(totalSaved)} (${totalPercent}%)`);
  console.log('='.repeat(50));
  console.log('\n✅ Compression complete!');
  console.log(`💾 Original files backed up to: ${BACKUP_DIR}`);
}

// Run the script
compressAssets().catch(error => {
  console.error('Fatal error:', error);
  process.exit(1);
});
