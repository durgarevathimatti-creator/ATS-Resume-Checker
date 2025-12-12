<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>AI Resume ATS Checker & Enhancer</title>
    <!-- Tailwind CSS CDN -->
    <script src="https://cdn.tailwindcss.com"></script>
    <link href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.0/css/all.min.css" rel="stylesheet">
    <style>
        .gauge { width: 200px; height: 100px; }
        .loader { border: 4px solid #f3f3f3; border-top: 4px solid #3b82f6; border-radius: 50%; width: 40px; height: 40px; animation: spin 1s linear infinite; display: none; margin: 20px auto; }
        @keyframes spin { 0% { transform: rotate(0deg); } 100% { transform: rotate(360deg); } }
    </style>
</head>
<body class="bg-gradient-to-br from-blue-50 to-indigo-100 min-h-screen">

<div class="container mx-auto px-4 py-12 max-w-5xl">
    <div class="text-center mb-10">
        <h1 class="text-5xl font-bold text-gray-800 mb-4">
            AI Resume ATS Checker & Enhancer
        </h1>
        <p class="text-xl text-gray-600">Upload your resume → Paste job description → Get 90%+ ATS Score in seconds!</p>
    </div>

    <div class="bg-white rounded-3xl shadow-2xl p-8 md:p-12">
        <form id="resumeForm" enctype="multipart/form-data">
            <div class="grid md:grid-cols-2 gap-8 mb-8">

                <!-- Left Side - Inputs -->
                <div>
                    <h2 class="text-2xl font-semibold mb-6 text-indigo-700">1. Upload Resume & Job Details</h2>

                    <div class="mb-6">
                        <label class="block text-sm font-medium text-gray-700 mb-2">Resume (PDF or DOCX)</label>
                        <input type="file" name="resume" id="resume" accept=".pdf,.docx" required
                               class="block w-full text-sm text-gray-900 border border-gray-300 rounded-lg cursor-pointer bg-gray-50 focus:outline-none focus:border-indigo-500 p-3">
                    </div>

                    <div class="mb-6">
                        <label class="block text-sm font-medium text-gray-700 mb-2">Company Name</label>
                        <input type="text" id="company" required placeholder="e.g. Google, Microsoft"
                               class="w-full px-4 py-3 border border-gray-300 rounded-lg focus:ring-2 focus:ring-indigo-500 focus:border-transparent">
                    </div>

                    <div class="mb-6">
                        <label class="block text-sm font-medium text-gray-700 mb-2">Job Title</label>
                        <input type="text" id="jobTitle" required placeholder="e.g. Senior Java Developer"
                               class="w-full px-4 py-3 border border-gray-300 rounded-lg focus:ring-2 focus:ring-indigo-500 focus:border-transparent">
                    </div>

                    <div class="mb-6">
                        <label class="block text-sm font-medium text-gray-700 mb-2">Job Description (Paste full JD)</label>
                        <textarea id="jobDescription" rows="10" required placeholder="Paste the complete job description here..."
                                  class="w-full px-4 py-3 border border-gray-300 rounded-lg focus:ring-2 focus:ring-indigo-500 focus:border-transparent"></textarea>
                    </div>

                    <button type="submit"
                            class="w-full bg-gradient-to-r from-indigo-600 to-purple-600 hover:from-indigo-700 hover:to-purple-700 text-white font-bold py-4 px-8 rounded-xl text-lg shadow-lg transform transition hover:scale-105 flex items-center justify-center">
                        <i class="fas fa-solid fa-wand-magic-sparkles mr-3"></i>
                        Analyze & Enhance My Resume
                    </button>
                </div>

                <!-- Right Side - Results -->
                <div id="resultsSection" class="hidden">
                    <h2 class="text-2xl font-semibold mb-6 text-green-700">2. Your ATS Report</h2>

                    <div class="bg-gradient-to-r from-amber-50 to-orange-50 p-6 rounded-2xl mb-6 border-2 border-amber-200">
                        <div class="text-center">
                            <h3 class="text-6xl font-bold text-amber-600" id="atsScore">--</h3>
                            <p class="text-xl font-medium text-gray-700 mt-2">ATS Compatibility Score</p>
                            <div class="mt-4 h-4 bg-gray-200 rounded-full overflow-hidden">
                                <div id="scoreBar" class="h-4 bg-gradient-to-r from-red-500 via-yellow-500 to-green-500 rounded-full transition-all duration-1000" style="width: 0%"></div>
                            </div>
                        </div>
                    </div>

                    <div class="grid grid-cols-2 gap-4 mb-6">
                        <div class="bg-blue-50 p-4 rounded-xl text-center">
                            <p class="text-3xl font-bold text-blue-600" id="keywordMatch">0%</p>
                            <p class="text-sm text-gray-600">Keyword Match</p>
                        </div>
                        <div class="bg-green-50 p-4 rounded-xl text-center">
                            <p class="text-3xl font-bold text-green-600" id="skillsCoverage">0%</p>
                            <p class="text-sm text-gray-600">Skills Coverage</p>
                        </div>
                    </div>

                    <div id="enhancedResumeSection" class="mt-8 hidden">
                        <h3 class="text-2xl font-bold text-purple-700 mb-4">Enhanced Resume (ATS-Optimized)</h3>
                        <pre id="enhancedResumeText" class="bg-gray-100 p-6 rounded-xl text-sm leading-relaxed whitespace-pre-wrap font-mono"></pre>
                        <button type="button" id="downloadPdf"
                                class="mt-4 bg-red-600 hover:bg-red-700 text-white font-bold py-3 px-8 rounded-xl flex items-center mx-auto">
                            <i class="fas fa-file-pdf mr-2"></i> Download Enhanced PDF
                        </button>
                    </div>
                </div>
            </div>

            <div class="loader" id="loader"></div>
            <div id="error" class="hidden bg-red-100 border border-red-400 text-red-700 px-6 py-4 rounded-xl mt-6"></div>
        </form>
    </div>
</div>

<script>
document.getElementById('resumeForm').onsubmit = async function(e) {
    e.preventDefault();

    const formData = new FormData();
    formData.append('resume', document.getElementById('resume').files[0]);
    formData.append('jobDescription', document.getElementById('jobDescription').value);
    formData.append('company', document.getElementById('company').value);
    formData.append('jobTitle', document.getElementById('jobTitle').value);

    // Show loader
    document.getElementById('loader').style.display = 'block';
    document.getElementById('resultsSection').classList.add('hidden');
    document.getElementById('error').classList.add('hidden');

    try {
        const response = await fetch('/api/analyze/resume', {
            method: 'POST',
            body: formData
        });

        const result = await response.json();

        document.getElementById('loader').style.display = 'none';

        if (!response.ok) {
            throw new Error(result.error || 'Analysis failed');
        }

        // Parse the AI JSON response
        const data = JSON.parse(result.analysis); // Because we returned raw string

        // Update UI
        document.getElementById('atsScore').textContent = data.atsScore + '%';
        document.getElementById('keywordMatch').textContent = data.breakdown.keywordMatchPercent + '%';
        document.getElementById('skillsCoverage').textContent = data.breakdown.skillsCoveragePercent + '%';

        // Animate score bar
        document.getElementById('scoreBar').style.width = data.atsScore + '%';

        // Show enhanced resume
        document.getElementById('enhancedResumeText').textContent = data.fullEnhancedResume;
        document.getElementById('enhancedResumeSection').classList.remove('hidden');
        document.getElementById('resultsSection').classList.remove('hidden');

    } catch (err) {
        document.getElementById('loader').style.display = 'none';
        document.getElementById('error').textContent = 'Error: ' + err.message;
        document.getElementById('error').classList.remove('hidden');
    }
};

// Download PDF
document.getElementById('downloadPdf').onclick = async () => {
    const text = document.getElementById('enhancedResumeText').textContent;
    const response = await fetch('/api/analyze/export-pdf', {
        method: 'POST',
        headers: { 'Content-Type': 'text/plain' },
        body: text
    });
    const blob = await response.blob();
    const url = window.URL.createObjectURL(blob);
    const a = document.createElement('a');
    a.href = url;
    a.download = 'My_Enhanced_ATS_Resume.pdf';
    a.click();
};
</script>

</body>
</html>