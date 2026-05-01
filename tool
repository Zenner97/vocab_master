import React, { useState, useMemo, useEffect } from 'react';
import { Book, Layers, Edit3, CheckCircle, XCircle, ChevronRight, ChevronLeft, RefreshCw, Search, ArrowRight, Volume2 } from 'lucide-react';

// Helper function for text-to-speech
const playAudio = (text, e) => {
  if (e) e.stopPropagation(); // Prevents the flashcard from flipping when clicking the speaker
  if ('speechSynthesis' in window) {
    const utterance = new SpeechSynthesisUtterance(text);
    utterance.lang = 'en-US';
    window.speechSynthesis.speak(utterance);
  }
};

// Full vocabulary list with translations, root forms, and context sentences
const vocabulary = [
  { word: "International", root: "Nation", translation: "Международный", sentence: "English is an {international} language.", hint: "nation" },
  { word: "Beautiful", root: "Beauty", translation: "Красивый", sentence: "She was wearing a {beautiful} dress.", hint: "beauty" },
  { word: "Pleasure", root: "Please", translation: "Удовольствие", sentence: "It is a {pleasure} to meet you.", hint: "please" },
  { word: "Traditional", root: "Tradition", translation: "Традиционный", sentence: "We ate {traditional} local food.", hint: "tradition" },
  { word: "Different", root: "Differ", translation: "Другой, различный", sentence: "My sister and I are very {different}.", hint: "differ" },
  { word: "Impressive", root: "Impress", translation: "Впечатляющий", sentence: "The view from the mountain was {impressive}.", hint: "impress" },
  { word: "Famous", root: "Fame", translation: "Знаменитый", sentence: "He wants to be a {famous} actor.", hint: "fame" },
  { word: "Successful", root: "Success", translation: "Успешный", sentence: "She is a {successful} businesswoman.", hint: "success" },
  { word: "Creative", root: "Create", translation: "Творческий", sentence: "You need to be {creative} to write a good story.", hint: "create" },
  { word: "Endless", root: "End", translation: "Бесконечный", sentence: "The road seemed {endless}.", hint: "end" },
  { word: "Appearance", root: "Appear", translation: "Внешность, появление", sentence: "Don't judge a person by their {appearance}.", hint: "appear" },
  { word: "Disappear", root: "Appear", translation: "Исчезать", sentence: "The magician made the rabbit {disappear}.", hint: "appear" },
  { word: "Wonderful", root: "Wonder", translation: "Замечательный", sentence: "We had a {wonderful} time at the party.", hint: "wonder" },
  { word: "Impossible", root: "Possible", translation: "Невозможный", sentence: "It is {impossible} to breathe underwater.", hint: "possible" },
  { word: "Kindness", root: "Kind", translation: "Доброта", sentence: "Thank you for your {kindness}.", hint: "kind" },
  { word: "Unlucky", root: "Luck", translation: "Невезучий", sentence: "He was {unlucky} to lose his keys today.", hint: "luck" },
  { word: "Unfair", root: "Fair", translation: "Несправедливый", sentence: "It's {unfair} that I have to do all the work.", hint: "fair" },
  { word: "Composer", root: "Compose", translation: "Композитор", sentence: "Mozart was a brilliant {composer}.", hint: "compose" },
  { word: "Tasty", root: "Taste", translation: "Вкусный", sentence: "This cake is very {tasty}.", hint: "taste" },
  { word: "Musician", root: "Music", translation: "Музыкант", sentence: "Her brother is a talented {musician}.", hint: "music" },
  { word: "Musical", root: "Music", translation: "Музыкальный", sentence: "She plays three {musical} instruments.", hint: "music" },
  { word: "Combination", root: "Combine", translation: "Комбинация, сочетание", sentence: "Pink is a {combination} of red and white.", hint: "combine" },
  { word: "Scientist", root: "Science", translation: "Ученый", sentence: "The {scientist} discovered a new planet.", hint: "science" },
  { word: "Science", root: "Science", translation: "Наука", sentence: "Biology is my favorite {science} subject.", hint: "science" },
  { word: "Exciting", root: "Excite", translation: "Захватывающий", sentence: "Riding a rollercoaster is an {exciting} experience.", hint: "excite" },
  { word: "Explanation", root: "Explain", translation: "Объяснение", sentence: "The teacher gave a clear {explanation} of the rule.", hint: "explain" },
  { word: "Healthy", root: "Health", translation: "Здоровый", sentence: "Eating vegetables is part of a {healthy} diet.", hint: "health" },
  { word: "Unhealthy", root: "Health", translation: "Нездоровый", sentence: "Fast food is often {unhealthy}.", hint: "health" },
  { word: "Probably", root: "Probable", translation: "Вероятно", sentence: "It will {probably} rain tomorrow.", hint: "probable" },
  { word: "Disapprove", root: "Approve", translation: "Не одобрять", sentence: "My parents {disapprove} of my new haircut.", hint: "approve" },
  { word: "Educational", root: "Educate", translation: "Образовательный", sentence: "We watched an {educational} documentary.", hint: "educate" },
  { word: "Entertainment", root: "Entertain", translation: "Развлечение", sentence: "The hotel provides live {entertainment} in the evenings.", hint: "entertain" },
  { word: "Skillful", root: "Skill", translation: "Умелый, искусный", sentence: "He is a very {skillful} player.", hint: "skill" },
  { word: "Personal", root: "Person", translation: "Личный", sentence: "Please do not read my {personal} diary.", hint: "person" },
  { word: "Development", root: "Develop", translation: "Развитие", sentence: "Reading is good for your brain's {development}.", hint: "develop" },
  { word: "Natural", root: "Nature", translation: "Естественный, природный", sentence: "We prefer products made from {natural} ingredients.", hint: "nature" },
  { word: "Gladly", root: "Glad", translation: "С удовольствием", sentence: "I will {gladly} help you with your homework.", hint: "glad" },
  { word: "Fantastic", root: "Fantasy", translation: "Фантастический", sentence: "We had a {fantastic} holiday in Spain.", hint: "fantasy" },
  { word: "Artist", root: "Art", translation: "Художник", sentence: "Picasso is a famous {artist}.", hint: "art" },
  { word: "Visitor", root: "Visit", translation: "Посетитель", sentence: "The museum had its millionth {visitor} today.", hint: "visit" },
  { word: "Boring", root: "Bore", translation: "Скучный", sentence: "The movie was so {boring} that I fell asleep.", hint: "bore" },
  { word: "Properly", root: "Proper", translation: "Правильно, должным образом", sentence: "Make sure you close the door {properly}.", hint: "proper" },
  { word: "Unfortunately", root: "Fortune", translation: "К сожалению", sentence: "{Unfortunately}, I cannot come to your party.", hint: "fortune" },
  { word: "Fortunately", root: "Fortune", translation: "К счастью", sentence: "{Fortunately}, no one was hurt in the accident.", hint: "fortune" },
  { word: "Disagree", root: "Agree", translation: "Не соглашаться", sentence: "I strongly {disagree} with your opinion.", hint: "agree" },
  { word: "Imagination", root: "Imagine", translation: "Воображение", sentence: "Children have a very rich {imagination}.", hint: "imagine" },
  { word: "Writer", root: "Write", translation: "Писатель", sentence: "J.K. Rowling is a very successful {writer}.", hint: "write" },
  { word: "Effective", root: "Effect", translation: "Эффективный", sentence: "This medicine is highly {effective}.", hint: "effect" },
  { word: "Quickly", root: "Quick", translation: "Быстро", sentence: "He ran {quickly} to catch the bus.", hint: "quick" },
  { word: "Funny", root: "Fun", translation: "Смешной", sentence: "He told a really {funny} joke.", hint: "fun" },
  { word: "Actually", root: "Actual", translation: "На самом деле", sentence: "I thought it was a dog, but it was {actually} a fox.", hint: "actual" },
  { word: "Exactly", root: "Exact", translation: "Точно", sentence: "That is {exactly} what I meant!", hint: "exact" },
  { word: "Protection", root: "Protect", translation: "Защита", sentence: "Sunglasses offer {protection} for your eyes.", hint: "protect" },
  { word: "Ecological", root: "Ecology", translation: "Экологический", sentence: "Electric cars are an {ecological} choice.", hint: "ecology" },
  { word: "Mice", root: "Mouse", translation: "Мыши (мн.ч.)", sentence: "The cat caught three {mice} in the barn.", hint: "mouse" },
  { word: "Geese", root: "Goose", translation: "Гуси (мн.ч.)", sentence: "Look at the flock of {geese} flying south.", hint: "goose" },
  { word: "Noisy", root: "Noise", translation: "Шумный", sentence: "The classroom was very {noisy} before the teacher arrived.", hint: "noise" },
  { word: "Peaceful", root: "Peace", translation: "Мирный, спокойный", sentence: "The lake is very {peaceful} early in the morning.", hint: "peace" },
  { word: "Unforgettable", root: "Forget", translation: "Незабываемый", sentence: "Our trip to Paris was an {unforgettable} experience.", hint: "forget" },
  { word: "Fifth", root: "Five", translation: "Пятый", sentence: "She finished in {fifth} place in the race.", hint: "five" },
  { word: "Successfully", root: "Success", translation: "Успешно", sentence: "He {successfully} passed all his exams.", hint: "success" },
  { word: "Certainly", root: "Certain", translation: "Конечно, безусловно", sentence: "I will {certainly} let you know when I arrive.", hint: "certain" },
  { word: "Scientific", root: "Science", translation: "Научный", sentence: "They are conducting a {scientific} experiment.", hint: "science" },
  { word: "Physics", root: "Physic", translation: "Физика", sentence: "{Physics} helps us understand how the universe works.", hint: "physic" }
].sort((a, b) => a.word.localeCompare(b.word));

export default function App() {
  const [activeTab, setActiveTab] = useState('study');

  return (
    <div className="min-h-screen bg-slate-50 text-slate-800 font-sans">
      {/* Header */}
      <header className="bg-indigo-600 text-white shadow-md sticky top-0 z-10">
        <div className="max-w-4xl mx-auto px-4 py-4 sm:px-6 lg:px-8">
          <div className="flex items-center justify-between">
            <h1 className="text-2xl font-bold flex items-center gap-2">
              <Book className="w-7 h-7" />
              Vocab Master
            </h1>
          </div>
          
          {/* Navigation Tabs */}
          <nav className="flex space-x-1 sm:space-x-4 mt-6 overflow-x-auto pb-2 scrollbar-hide">
            <button
              onClick={() => setActiveTab('study')}
              className={`flex items-center gap-2 px-4 py-2 rounded-lg text-sm font-medium transition-colors whitespace-nowrap ${
                activeTab === 'study' ? 'bg-white text-indigo-700' : 'text-indigo-100 hover:bg-indigo-500'
              }`}
            >
              <Book className="w-4 h-4" /> Dictionary
            </button>
            <button
              onClick={() => setActiveTab('flashcards')}
              className={`flex items-center gap-2 px-4 py-2 rounded-lg text-sm font-medium transition-colors whitespace-nowrap ${
                activeTab === 'flashcards' ? 'bg-white text-indigo-700' : 'text-indigo-100 hover:bg-indigo-500'
              }`}
            >
              <Layers className="w-4 h-4" /> Flashcards
            </button>
            <button
              onClick={() => setActiveTab('context')}
              className={`flex items-center gap-2 px-4 py-2 rounded-lg text-sm font-medium transition-colors whitespace-nowrap ${
                activeTab === 'context' ? 'bg-white text-indigo-700' : 'text-indigo-100 hover:bg-indigo-500'
              }`}
            >
              <Edit3 className="w-4 h-4" /> Context & Forms Quiz
            </button>
          </nav>
        </div>
      </header>

      {/* Main Content Area */}
      <main className="max-w-4xl mx-auto px-4 py-8 sm:px-6 lg:px-8">
        {activeTab === 'study' && <StudyTab />}
        {activeTab === 'flashcards' && <FlashcardsTab />}
        {activeTab === 'context' && <ContextQuizTab />}
      </main>
    </div>
  );
}

// ==========================================
// 1. STUDY TAB (Dictionary View)
// ==========================================
function StudyTab() {
  const [searchTerm, setSearchTerm] = useState('');

  const filteredVocab = useMemo(() => {
    return vocabulary.filter(item => 
      item.word.toLowerCase().includes(searchTerm.toLowerCase()) ||
      item.translation.toLowerCase().includes(searchTerm.toLowerCase())
    );
  }, [searchTerm]);

  return (
    <div className="space-y-6">
      <div className="relative">
        <Search className="absolute left-3 top-1/2 transform -translate-y-1/2 text-slate-400 w-5 h-5" />
        <input
          type="text"
          placeholder="Search words or translations..."
          className="w-full pl-10 pr-4 py-3 rounded-xl border border-slate-200 focus:outline-none focus:ring-2 focus:ring-indigo-500 shadow-sm"
          value={searchTerm}
          onChange={(e) => setSearchTerm(e.target.value)}
        />
      </div>

      <div className="grid gap-4 sm:grid-cols-2">
        {filteredVocab.map((item, index) => (
          <div key={index} className="bg-white p-5 rounded-xl border border-slate-200 shadow-sm hover:shadow-md transition-shadow">
            <div className="flex justify-between items-start mb-2">
              <div className="flex items-center gap-2">
                <h3 className="text-xl font-bold text-indigo-900">{item.word}</h3>
                <button 
                  type="button"
                  onClick={(e) => playAudio(item.word, e)}
                  className="p-1.5 text-slate-400 hover:text-indigo-600 rounded-full hover:bg-indigo-50 transition-colors focus:outline-none"
                  title="Listen to pronunciation"
                >
                  <Volume2 className="w-5 h-5" />
                </button>
              </div>
              <span className="text-xs font-semibold bg-indigo-50 text-indigo-600 px-2 py-1 rounded-full border border-indigo-100">
                root: {item.root.toLowerCase()}
              </span>
            </div>
            <p className="text-slate-600 font-medium mb-3">{item.translation}</p>
            <div className="bg-slate-50 p-3 rounded-lg text-sm text-slate-700 italic border border-slate-100">
              "{item.sentence.replace(/{|}/g, '')}"
            </div>
          </div>
        ))}
        {filteredVocab.length === 0 && (
          <div className="col-span-full text-center py-10 text-slate-500">
            No words found matching "{searchTerm}"
          </div>
        )}
      </div>
    </div>
  );
}

// ==========================================
// 2. FLASHCARDS TAB
// ==========================================
function FlashcardsTab() {
  const [currentIndex, setCurrentIndex] = useState(0);
  const [isFlipped, setIsFlipped] = useState(false);
  const [cards, setCards] = useState([...vocabulary].sort(() => Math.random() - 0.5)); // Shuffle initially

  const nextCard = () => {
    setIsFlipped(false);
    setTimeout(() => {
      setCurrentIndex((prev) => (prev + 1) % cards.length);
    }, 150);
  };

  const prevCard = () => {
    setIsFlipped(false);
    setTimeout(() => {
      setCurrentIndex((prev) => (prev - 1 + cards.length) % cards.length);
    }, 150);
  };

  const shuffleCards = () => {
    setIsFlipped(false);
    setTimeout(() => {
      setCards([...vocabulary].sort(() => Math.random() - 0.5));
      setCurrentIndex(0);
    }, 150);
  };

  const currentCard = cards[currentIndex];

  return (
    <div className="flex flex-col items-center max-w-lg mx-auto">
      <div className="w-full flex justify-between items-center mb-6">
        <span className="text-sm font-semibold text-slate-500">
          Card {currentIndex + 1} of {cards.length}
        </span>
        <button 
          onClick={shuffleCards}
          className="flex items-center gap-1 text-sm text-indigo-600 hover:text-indigo-800 font-medium"
        >
          <RefreshCw className="w-4 h-4" /> Shuffle
        </button>
      </div>

      {/* The Flashcard */}
      <div 
        className="w-full h-80 perspective-1000 cursor-pointer"
        onClick={() => setIsFlipped(!isFlipped)}
      >
        <div className={`relative w-full h-full transition-transform duration-500 transform-style-3d ${isFlipped ? 'rotate-y-180' : ''}`}>
          
          {/* Front (English) */}
          <div className="absolute w-full h-full backface-hidden bg-white border-2 border-slate-200 rounded-2xl shadow-lg flex flex-col items-center justify-center p-8 text-center">
            <button 
              type="button"
              onClick={(e) => playAudio(currentCard.word, e)}
              className="absolute top-4 right-4 p-2 text-slate-400 hover:text-indigo-600 bg-slate-50 hover:bg-indigo-50 rounded-full transition-colors z-10 focus:outline-none"
              title="Listen to pronunciation"
            >
              <Volume2 className="w-6 h-6" />
            </button>
            <span className="text-indigo-500 text-sm font-bold uppercase tracking-widest mb-4">English</span>
            <h2 className="text-4xl font-extrabold text-slate-800">{currentCard.word}</h2>
            <p className="text-slate-400 mt-6 text-sm">Tap to flip</p>
          </div>

          {/* Back (Russian & Context) */}
          <div className="absolute w-full h-full backface-hidden bg-indigo-50 border-2 border-indigo-200 rounded-2xl shadow-lg flex flex-col items-center justify-center p-8 text-center rotate-y-180">
            <span className="text-indigo-500 text-sm font-bold uppercase tracking-widest mb-4">Russian</span>
            <h2 className="text-3xl font-bold text-slate-800 mb-4">{currentCard.translation}</h2>
            <div className="bg-white p-3 rounded border border-indigo-100 text-sm italic text-slate-600 w-full">
              {currentCard.sentence.replace(/{|}/g, '')}
            </div>
            <p className="text-indigo-300 mt-6 text-sm">Tap to flip back</p>
          </div>

        </div>
      </div>

      {/* Controls */}
      <div className="flex gap-4 mt-8 w-full">
        <button 
          onClick={prevCard}
          className="flex-1 bg-white border border-slate-200 text-slate-700 py-3 rounded-xl font-bold flex items-center justify-center gap-2 hover:bg-slate-50 transition-colors shadow-sm"
        >
          <ChevronLeft className="w-5 h-5" /> Prev
        </button>
        <button 
          onClick={nextCard}
          className="flex-1 bg-indigo-600 text-white py-3 rounded-xl font-bold flex items-center justify-center gap-2 hover:bg-indigo-700 transition-colors shadow-sm"
        >
          Next <ChevronRight className="w-5 h-5" />
        </button>
      </div>
      
      <style dangerouslySetInnerHTML={{__html: `
        .perspective-1000 { perspective: 1000px; }
        .transform-style-3d { transform-style: preserve-3d; }
        .backface-hidden { backface-visibility: hidden; }
        .rotate-y-180 { transform: rotateY(180deg); }
      `}} />
    </div>
  );
}

// ==========================================
// 3. CONTEXT & FORMS QUIZ TAB
// ==========================================
function ContextQuizTab() {
  const [questions, setQuestions] = useState([]);
  const [currentIndex, setCurrentIndex] = useState(0);
  const [userInput, setUserInput] = useState('');
  const [status, setStatus] = useState('idle'); // idle, correct, incorrect
  const [score, setScore] = useState(0);
  const [quizFinished, setQuizFinished] = useState(false);

  // Initialize randomized questions
  useEffect(() => {
    startNewQuiz();
  }, []);

  const startNewQuiz = () => {
    const shuffled = [...vocabulary].sort(() => Math.random() - 0.5); // Uses all words
    setQuestions(shuffled);
    setCurrentIndex(0);
    setScore(0);
    setUserInput('');
    setStatus('idle');
    setQuizFinished(false);
  };

  if (questions.length === 0) return <div>Loading...</div>;

  const currentQ = questions[currentIndex];
  
  // Format the sentence to create a blank
  const sentenceParts = currentQ.sentence.split(/{.*?}/);
  
  const checkAnswer = (e) => {
    if (e) e.preventDefault();
    
    // Treat empty input or incorrect input as 'incorrect' so the answer is revealed
    const isCorrect = userInput.trim().toLowerCase() === currentQ.word.toLowerCase();
    
    if (isCorrect) {
      setStatus('correct');
      setScore(s => s + 1);
    } else {
      setStatus('incorrect');
    }
  };

  const handleNext = () => {
    if (currentIndex + 1 >= questions.length) {
      setQuizFinished(true);
    } else {
      setCurrentIndex(c => c + 1);
      setUserInput('');
      setStatus('idle');
    }
  };

  if (quizFinished) {
    return (
      <div className="max-w-xl mx-auto bg-white p-8 rounded-2xl shadow-sm border border-slate-200 text-center">
        <div className="w-20 h-20 bg-indigo-100 rounded-full flex items-center justify-center mx-auto mb-6">
          <CheckCircle className="w-10 h-10 text-indigo-600" />
        </div>
        <h2 className="text-3xl font-bold text-slate-800 mb-2">Quiz Complete!</h2>
        <p className="text-lg text-slate-600 mb-8">
          You scored <span className="font-bold text-indigo-600">{score}</span> out of {questions.length}
        </p>
        <button 
          onClick={startNewQuiz}
          className="bg-indigo-600 text-white px-8 py-3 rounded-xl font-bold hover:bg-indigo-700 transition-colors inline-flex items-center gap-2"
        >
          <RefreshCw className="w-5 h-5" /> Try Again
        </button>
      </div>
    );
  }

  return (
    <div className="max-w-2xl mx-auto">
      {/* Progress Bar */}
      <div className="mb-8">
        <div className="flex justify-between text-sm font-semibold text-slate-500 mb-2">
          <span>Question {currentIndex + 1} of {questions.length}</span>
          <span>Score: {score}</span>
        </div>
        <div className="w-full bg-slate-200 rounded-full h-2.5">
          <div 
            className="bg-indigo-600 h-2.5 rounded-full transition-all duration-300" 
            style={{ width: `${((currentIndex) / questions.length) * 100}%` }}
          ></div>
        </div>
      </div>

      <div className="bg-white p-6 sm:p-10 rounded-2xl shadow-sm border border-slate-200 relative overflow-hidden">
        
        <h3 className="text-lg font-bold text-slate-800 mb-6 flex items-center gap-2">
          <Edit3 className="w-5 h-5 text-indigo-500"/>
          Build the correct word form:
        </h3>

        {/* The Sentence */}
        <div className="text-xl sm:text-2xl leading-relaxed text-slate-700 mb-8 font-medium">
          {sentenceParts[0]}
          <span className="inline-block border-b-2 border-slate-400 mx-2 w-32 sm:w-48 text-center text-indigo-600 px-2 font-bold min-h-[1.5em]">
             {status === 'idle' ? '?' : currentQ.word}
          </span>
          {sentenceParts[1]}
        </div>

        {/* Root Word Hint */}
        <div className="bg-indigo-50 border border-indigo-100 rounded-lg p-4 mb-8 flex items-center justify-between">
          <span className="text-sm font-semibold text-indigo-800">Root Word / Hint:</span>
          <span className="text-lg font-bold text-indigo-600 uppercase tracking-widest bg-white px-4 py-1 rounded border border-indigo-200 shadow-sm">
            {currentQ.hint}
          </span>
        </div>

        {/* Form area */}
        {status === 'idle' ? (
          <form onSubmit={checkAnswer} className="flex flex-col sm:flex-row gap-4">
            <input
              type="text"
              autoFocus
              value={userInput}
              onChange={(e) => setUserInput(e.target.value)}
              placeholder="Type or click Check for answer..."
              className="flex-1 px-4 py-3 border-2 border-slate-200 rounded-xl focus:outline-none focus:border-indigo-500 focus:ring-4 focus:ring-indigo-100 text-lg transition-all"
            />
            <button 
              type="submit"
              className="bg-indigo-600 text-white px-8 py-3 rounded-xl font-bold hover:bg-indigo-700 transition-colors shadow-sm"
            >
              Check
            </button>
          </form>
        ) : (
          <div className={`p-4 rounded-xl border-2 ${status === 'correct' ? 'bg-green-50 border-green-200' : 'bg-red-50 border-red-200'}`}>
            <div className="flex items-start justify-between">
              <div className="flex items-center gap-3">
                {status === 'correct' ? (
                  <CheckCircle className="w-6 h-6 text-green-500 flex-shrink-0" />
                ) : (
                  <XCircle className="w-6 h-6 text-red-500 flex-shrink-0" />
                )}
                <div>
                  <h4 className={`font-bold ${status === 'correct' ? 'text-green-800' : 'text-red-800'}`}>
                    {status === 'correct' ? 'Excellent!' : userInput.trim() === '' ? 'Here is the answer:' : 'Not quite right.'}
                  </h4>
                  {status === 'incorrect' && (
                    <p className="text-sm mt-1 text-red-600">
                      {userInput.trim() !== '' && <>You typed <span className="line-through">{userInput}</span>. </>}
                      The correct word is <span className="font-bold">{currentQ.word}</span>.
                    </p>
                  )}
                  <p className="text-sm mt-2 text-slate-600 italic">
                    Translation: {currentQ.translation}
                  </p>
                </div>
              </div>
              <button 
                onClick={handleNext}
                autoFocus
                className="bg-white border border-slate-300 text-slate-700 px-4 py-2 rounded-lg font-bold hover:bg-slate-50 transition-colors flex items-center gap-1 shadow-sm"
              >
                Next <ArrowRight className="w-4 h-4" />
              </button>
            </div>
          </div>
        )}
      </div>
    </div>
  );
}
