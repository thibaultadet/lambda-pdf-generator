import chromium from '@sparticuz/chromium';
import puppeteer from 'puppeteer-core';

// Lambda handler: expects event with { html: string, pdfOptions?: PuppeteerPDFOptions }
export const handler = async (event) => {
  try {
    const body = typeof event === 'string' ? JSON.parse(event) : event;
    const html = body?.html;
    const pdfOptions = body?.pdfOptions || {};

    if (!html || typeof html !== 'string') {
      return {
        ok: false,
        error: 'Missing or invalid `html` string in payload.'
      };
    }

    // Configure Chromium for Lambda
    const executablePath = await chromium.executablePath();
    const browser = await puppeteer.launch({
      args: chromium.args,
      defaultViewport: chromium.defaultViewport,
      executablePath,
      headless: chromium.headless,
    });

    const page = await browser.newPage();
    await page.setContent(html, { waitUntil: ['load', 'networkidle0'] });

    const pdfBuffer = await page.pdf({
      format: 'A4',
      printBackground: true,
      ...pdfOptions,
    });

    await browser.close();

    return {
      ok: true,
      contentType: 'application/pdf',
      pdf: pdfBuffer.toString('base64'),
    };
  } catch (error) {
    // Ensure errors are serializable
    return {
      ok: false,
      error: error?.message || 'Unknown error generating PDF',
    };
  }
};


