<template>
  <div class="help-container">
    <div class="help-header">
      <h1>Help & FAQ</h1>
      <p>Find answers to common questions about the Student Research Management System</p>
    </div>

    <!-- Search FAQ -->
    <div class="search-section">
      <input
        v-model="searchQuery"
        type="text"
        placeholder="Search FAQs..."
        class="search-input"
      />
    </div>

    <!-- FAQ Categories -->
    <div class="faq-categories">
      <button
        v-for="category in categories"
        :key="category"
        @click="selectedCategory = category"
        :class="{ active: selectedCategory === category }"
        class="category-btn"
      >
        {{ category }}
      </button>
    </div>

    <!-- FAQ Items -->
    <div class="faq-container">
      <div
        v-for="item in filteredFAQs"
        :key="item.id"
        class="faq-item"
      >
        <button
          @click="toggleFAQ(item.id)"
          class="faq-question"
          :class="{ expanded: expandedFAQ === item.id }"
        >
          <span>{{ item.question }}</span>
          <span class="toggle-icon">+</span>
        </button>
        <div
          v-if="expandedFAQ === item.id"
          class="faq-answer"
        >
          <p>{{ item.answer }}</p>
        </div>
      </div>
    </div>

    <!-- Getting Started Section -->
    <div class="getting-started">
      <h2>Getting Started Guide</h2>
      <div class="guide-grid">
        <div class="guide-card">
          <h3>For Students</h3>
          <ul>
            <li>Create an account or login</li>
            <li>Create a new research project</li>
            <li>Upload your proposal</li>
            <li>Receive feedback from mentors</li>
            <li>Submit your final paper</li>
          </ul>
          <router-link to="/help#contact" class="btn-link">Contact Support</router-link>
        </div>
        <div class="guide-card">
          <h3>For Mentors</h3>
          <ul>
            <li>Login to access assigned projects</li>
            <li>Review student proposals</li>
            <li>Provide constructive feedback</li>
            <li>Approve or request revisions</li>
            <li>Grade final submissions</li>
          </ul>
          <router-link to="/help#contact" class="btn-link">Contact Support</router-link>
        </div>
        <div class="guide-card">
          <h3>For Administrators</h3>
          <ul>
            <li>Manage user accounts</li>
            <li>Assign mentors to projects</li>
            <li>View success paper archive</li>
            <li>Generate reports</li>
            <li>Monitor system activity</li>
          </ul>
          <router-link to="/help#contact" class="btn-link">Contact Support</router-link>
        </div>
      </div>
    </div>

    <!-- Contact Support CTA -->
    <div class="contact-cta">
      <h2>Can't find what you're looking for?</h2>
      <p>Our support team is here to help</p>
      <router-link to="/contact" class="btn-primary btn-large">Contact Support</router-link>
    </div>
  </div>
</template>

<script>
import { ref, computed } from 'vue'

export default {
  name: 'Help',
  setup() {
    const searchQuery = ref('')
    const selectedCategory = ref('General')
    const expandedFAQ = ref(null)

    const categories = [
      'General',
      'Account & Login',
      'Projects',
      'Submissions',
      'Feedback',
      'Archive',
      'Technical'
    ]

    const faqs = [
      {
        id: 1,
        category: 'General',
        question: 'What is the Student Research Management System?',
        answer: 'It is a comprehensive platform designed to manage the entire student research process, from project proposal to final paper submission. It facilitates collaboration between students, mentors, and administrators.'
      },
      {
        id: 2,
        category: 'General',
        question: 'How do I access the system?',
        answer: 'You can access the system through your web browser at the provided URL. Simply log in with your email and password. If you do not have credentials, contact your administrator.'
      },
      {
        id: 3,
        category: 'Account & Login',
        question: 'How do I reset my password?',
        answer: 'Click the "Forgot Password" link on the login page. Enter your email address and you will receive instructions to reset your password. If you do not receive an email, contact support.'
      },
      {
        id: 4,
        category: 'Account & Login',
        question: 'What are the different user roles?',
        answer: 'There are three main roles: Student (creates and manages projects), Teacher (reviews and provides feedback), and Administrator (manages the system). Your role determines what features you can access.'
      },
      {
        id: 5,
        category: 'Projects',
        question: 'How do I create a new project?',
        answer: 'Log in as a student, go to the Projects section, and click "Create New Project". Fill in the project title, description, and research field, then submit. Your project will be created in draft status.'
      },
      {
        id: 6,
        category: 'Projects',
        question: 'Can I edit my project after creation?',
        answer: 'Yes, you can edit your project details in draft status. However, once a mentor has been assigned and started reviewing, you may have limited editing capabilities. Contact your mentor for clarification.'
      },
      {
        id: 7,
        category: 'Submissions',
        question: 'How do I upload my proposal or paper?',
        answer: 'Go to your project detail page and click the "Upload" button. Select your PDF file and add any notes. The system automatically versions each submission so you can track changes.'
      },
      {
        id: 8,
        category: 'Submissions',
        question: 'What file formats are accepted?',
        answer: 'Currently, we accept PDF files. Other formats may be supported in future updates. Ensure your file is properly formatted before uploading.'
      },
      {
        id: 9,
        category: 'Feedback',
        question: 'How do mentors provide feedback?',
        answer: 'Mentors can view your submission and add comments directly in the system. They can approve, request revisions, or provide general feedback. You will be notified when feedback is added.'
      },
      {
        id: 10,
        category: 'Feedback',
        question: 'How long does it take to get feedback?',
        answer: 'Feedback timeframe depends on your mentor. Typically, expect feedback within 1-2 weeks. If you have not received feedback after that time, contact your mentor directly.'
      },
      {
        id: 11,
        category: 'Archive',
        question: 'How do I access the success paper archive?',
        answer: 'The success paper archive shows all approved and completed projects. Students can view completed projects in their dashboard. Admins can access the full archive from the Admin Dashboard.'
      },
      {
        id: 12,
        category: 'Archive',
        question: 'Can I download completed papers?',
        answer: 'Admins can download approved papers from the archive. Students can download their own approved papers from their project page. This ensures proper access control.'
      },
      {
        id: 13,
        category: 'Technical',
        question: 'The system is running slowly. What should I do?',
        answer: 'Try refreshing your browser or clearing your cache. If the issue persists, try using a different browser or device. If the problem continues, contact support with details about what you were doing.'
      },
      {
        id: 14,
        category: 'Technical',
        question: 'I see an error message. What should I do?',
        answer: 'Note the exact error message and the action you were performing. Take a screenshot if possible. Contact support with these details so they can help resolve the issue quickly.'
      },
      {
        id: 15,
        category: 'Technical',
        question: 'Is the system mobile-friendly?',
        answer: 'Yes! The system is fully responsive and works on mobile devices, tablets, and desktop computers. You can manage your projects from anywhere.'
      }
    ]

    const filteredFAQs = computed(() => {
      return faqs.filter(faq => {
        const matchesCategory = faq.category === selectedCategory.value
        const matchesSearch = searchQuery.value === '' ||
          faq.question.toLowerCase().includes(searchQuery.value.toLowerCase()) ||
          faq.answer.toLowerCase().includes(searchQuery.value.toLowerCase())
        return matchesCategory && matchesSearch
      })
    })

    const toggleFAQ = (id) => {
      expandedFAQ.value = expandedFAQ.value === id ? null : id
    }

    return {
      searchQuery,
      selectedCategory,
      categories,
      expandedFAQ,
      filteredFAQs,
      toggleFAQ
    }
  }
}
</script>

<style scoped>
.help-container {
  max-width: 900px;
  margin: 0 auto;
  padding: 20px;
}

.help-header {
  text-align: center;
  margin-bottom: 40px;
}

.help-header h1 {
  font-size: 32px;
  color: #333;
  margin: 0 0 10px 0;
}

.help-header p {
  font-size: 16px;
  color: #666;
  margin: 0;
}

.search-section {
  margin-bottom: 30px;
}

.search-input {
  width: 100%;
  padding: 12px 16px;
  font-size: 16px;
  border: 2px solid #e0e0e0;
  border-radius: 6px;
  transition: border-color 0.3s;
}

.search-input:focus {
  outline: none;
  border-color: #667eea;
}

.faq-categories {
  display: flex;
  flex-wrap: wrap;
  gap: 10px;
  margin-bottom: 30px;
  padding-bottom: 20px;
  border-bottom: 2px solid #e0e0e0;
}

.category-btn {
  padding: 8px 16px;
  background: #f5f5f5;
  border: 2px solid #e0e0e0;
  border-radius: 6px;
  cursor: pointer;
  font-weight: 600;
  color: #666;
  transition: all 0.3s;
}

.category-btn:hover {
  border-color: #667eea;
  color: #667eea;
}

.category-btn.active {
  background: #667eea;
  color: white;
  border-color: #667eea;
}

.faq-container {
  margin-bottom: 50px;
}

.faq-item {
  margin-bottom: 15px;
  background: white;
  border-radius: 6px;
  overflow: hidden;
  box-shadow: 0 2px 8px rgba(0, 0, 0, 0.05);
}

.faq-question {
  width: 100%;
  padding: 16px;
  background: #f9f9f9;
  border: none;
  cursor: pointer;
  display: flex;
  justify-content: space-between;
  align-items: center;
  font-size: 15px;
  font-weight: 600;
  color: #333;
  transition: background 0.3s;
}

.faq-question:hover {
  background: #f0f0f0;
}

.faq-question.expanded {
  background: #667eea;
  color: white;
}

.toggle-icon {
  font-size: 20px;
  transition: transform 0.3s;
}

.faq-question.expanded .toggle-icon {
  transform: rotate(45deg);
}

.faq-answer {
  padding: 20px;
  color: #666;
  line-height: 1.6;
  background: white;
}

.getting-started {
  margin-bottom: 50px;
}

.getting-started h2 {
  font-size: 24px;
  color: #333;
  margin-bottom: 25px;
}

.guide-grid {
  display: grid;
  grid-template-columns: repeat(auto-fit, minmax(250px, 1fr));
  gap: 20px;
}

.guide-card {
  background: white;
  padding: 25px;
  border-radius: 8px;
  box-shadow: 0 2px 8px rgba(0, 0, 0, 0.1);
}

.guide-card h3 {
  font-size: 18px;
  color: #333;
  margin: 0 0 15px 0;
}

.guide-card ul {
  list-style: none;
  padding: 0;
  margin: 0 0 20px 0;
}

.guide-card li {
  padding: 8px 0;
  color: #666;
  font-size: 14px;
  border-bottom: 1px solid #f0f0f0;
}

.guide-card li:last-child {
  border-bottom: none;
}

.btn-link {
  display: inline-block;
  padding: 8px 16px;
  background: #667eea;
  color: white;
  text-decoration: none;
  border-radius: 5px;
  font-size: 14px;
  font-weight: 600;
  transition: background 0.3s;
}

.btn-link:hover {
  background: #5568d3;
}

.contact-cta {
  text-align: center;
  background: #667eea;
  color: white;
  padding: 40px 20px;
  border-radius: 12px;
  box-shadow: 0 4px 20px rgba(102, 126, 234, 0.25);
  border-bottom: 4px solid #5568d3;
}

.contact-cta h2 {
  margin: 0 0 10px 0;
  font-size: 24px;
}

.contact-cta p {
  margin: 0 0 20px 0;
  font-size: 16px;
  opacity: 0.9;
}

.btn-primary {
  padding: 12px 24px;
  background: white;
  color: #667eea;
  border: none;
  border-radius: 5px;
  cursor: pointer;
  font-weight: 600;
  font-size: 14px;
  transition: all 0.3s;
  display: inline-block;
  text-decoration: none;
}

.btn-primary:hover {
  background: #f5f5f5;
}

.btn-large {
  padding: 14px 32px;
  font-size: 15px;
}

@media (max-width: 768px) {
  .help-container {
    padding: 15px;
  }

  .help-header h1 {
    font-size: 24px;
  }

  .faq-categories {
    gap: 8px;
  }

  .category-btn {
    padding: 6px 12px;
    font-size: 13px;
  }

  .guide-grid {
    grid-template-columns: 1fr;
  }

  .contact-cta {
    padding: 30px 15px;
  }

  .contact-cta h2 {
    font-size: 20px;
  }
}
</style>
