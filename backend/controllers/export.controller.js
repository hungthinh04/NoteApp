const asyncHandler = require('../middleware/asyncHandler');
const Note = require('../models/Note');
const { marked } = require('marked');
const puppeteer = require('puppeteer');

// @desc    Export note as Markdown
// @route   GET /api/notes/:id/export/md
// @access  Private
exports.exportMarkdown = asyncHandler(async (req, res) => {
  const note = await Note.findOne({
    _id: req.params.id,
    user: req.user._id,
  }).populate('tags', 'name');

  if (!note) {
    return res.status(404).json({
      status: 'error',
      message: 'Không tìm thấy ghi chú',
    });
  }

  let markdown = `# ${note.title}\n\n`;
  
  if (note.tags.length > 0) {
    markdown += `Tags: ${note.tags.map(t => `#${t.name}`).join(' ')}\n\n`;
  }
  
  markdown += `${note.content}\n\n`;
  markdown += `---\n`;
  markdown += `Tạo: ${new Date(note.createdAt).toLocaleString('vi-VN')}\n`;
  markdown += `Cập nhật: ${new Date(note.updatedAt).toLocaleString('vi-VN')}\n`;

  res.setHeader('Content-Type', 'text/markdown; charset=utf-8');
  res.setHeader('Content-Disposition', `attachment; filename="${note.title.replace(/[^a-z0-9]/gi, '_')}.md"`);
  res.send(markdown);
});

// @desc    Export note as HTML
// @route   GET /api/notes/:id/export/html
// @access  Private
exports.exportHTML = asyncHandler(async (req, res) => {
  const note = await Note.findOne({
    _id: req.params.id,
    user: req.user._id,
  }).populate('tags', 'name color');

  if (!note) {
    return res.status(404).json({
      status: 'error',
      message: 'Không tìm thấy ghi chú',
    });
  }

  const html = marked(note.content);
  
  const fullHTML = `<!DOCTYPE html>
<html>
<head>
  <meta charset="UTF-8">
  <title>${note.title}</title>
  <style>
    body {
      font-family: -apple-system, BlinkMacSystemFont, 'Segoe UI', sans-serif;
      max-width: 800px;
      margin: 40px auto;
      padding: 20px;
      line-height: 1.6;
    }
    h1 { color: #333; }
    .tags { margin: 20px 0; }
    .tag {
      display: inline-block;
      padding: 4px 12px;
      margin: 4px;
      border-radius: 12px;
      font-size: 12px;
      background: #f0f0f0;
    }
    .meta { color: #666; font-size: 12px; margin-top: 40px; }
  </style>
</head>
<body>
  <h1>${note.title}</h1>
  <div class="tags">
    ${note.tags.map(tag => `<span class="tag" style="background: ${tag.color}20; color: ${tag.color};">#${tag.name}</span>`).join('')}
  </div>
  <div>${html}</div>
  <div class="meta">
    <p>Tạo: ${new Date(note.createdAt).toLocaleString('vi-VN')}</p>
    <p>Cập nhật: ${new Date(note.updatedAt).toLocaleString('vi-VN')}</p>
  </div>
</body>
</html>`;

  res.setHeader('Content-Type', 'text/html; charset=utf-8');
  res.setHeader('Content-Disposition', `attachment; filename="${note.title.replace(/[^a-z0-9]/gi, '_')}.html"`);
  res.send(fullHTML);
});

// @desc    Export note as PDF
// @route   GET /api/notes/:id/export/pdf
// @access  Private
exports.exportPDF = asyncHandler(async (req, res) => {
  const note = await Note.findOne({
    _id: req.params.id,
    user: req.user._id,
  }).populate('tags', 'name color');

  if (!note) {
    return res.status(404).json({
      status: 'error',
      message: 'Không tìm thấy ghi chú',
    });
  }

  try {
    const html = marked(note.content);
    const htmlContent = `<!DOCTYPE html>
<html>
<head>
  <meta charset="UTF-8">
  <title>${note.title}</title>
  <style>
    body {
      font-family: -apple-system, BlinkMacSystemFont, 'Segoe UI', sans-serif;
      max-width: 800px;
      margin: 40px auto;
      padding: 20px;
      line-height: 1.6;
    }
    h1 { color: #333; }
    .tags { margin: 20px 0; }
    .tag {
      display: inline-block;
      padding: 4px 12px;
      margin: 4px;
      border-radius: 12px;
      font-size: 12px;
    }
    .meta { color: #666; font-size: 12px; margin-top: 40px; }
  </style>
</head>
<body>
  <h1>${note.title}</h1>
  <div class="tags">
    ${note.tags.map(tag => `<span class="tag" style="background: ${tag.color}20; color: ${tag.color};">#${tag.name}</span>`).join('')}
  </div>
  <div>${html}</div>
  <div class="meta">
    <p>Tạo: ${new Date(note.createdAt).toLocaleString('vi-VN')}</p>
    <p>Cập nhật: ${new Date(note.updatedAt).toLocaleString('vi-VN')}</p>
  </div>
</body>
</html>`;

    const browser = await puppeteer.launch({
      headless: true,
      args: ['--no-sandbox', '--disable-setuid-sandbox'],
    });
    const page = await browser.newPage();
    await page.setContent(htmlContent, { waitUntil: 'networkidle0' });
    const pdf = await page.pdf({
      format: 'A4',
      printBackground: true,
      margin: { top: '20px', right: '20px', bottom: '20px', left: '20px' },
    });
    await browser.close();

    res.setHeader('Content-Type', 'application/pdf');
    res.setHeader('Content-Disposition', `attachment; filename="${note.title.replace(/[^a-z0-9]/gi, '_')}.pdf"`);
    res.send(pdf);
  } catch (error) {
    console.error('PDF Export Error:', error);
    return res.status(500).json({
      status: 'error',
      message: 'Lỗi khi xuất PDF',
    });
  }
});

