const fs = require('fs');
const path = require('path');

const IMAGES_DIR = path.join(__dirname, '..', 'assets', 'images');
const MIN_SIZE_BYTES = 1024 * 1024; // 1MB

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
          arrayOfFiles.push({
            path: filePath,
            size: size,
            sizeMB: (size / 1024 / 1024).toFixed(2)
          });
        }
      }
    }
  });

  return arrayOfFiles;
}

const files = getAllImageFiles(IMAGES_DIR);
console.log(`Found ${files.length} images larger than 1MB:\n`);

files.forEach(file => {
  const relativePath = path.relative(IMAGES_DIR, file.path);
  console.log(`${relativePath} - ${file.sizeMB} MB`);
});

console.log(`\nTotal: ${files.length} files`);
