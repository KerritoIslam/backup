import 'package:mura/extensions/string.dart';
import 'package:mura/miscellaneous/constants/app_constants.dart';
import 'package:mura/objects/chat_message.dart';
import 'package:mura/objects/village_post.dart';
import 'package:mura/objects/goal.dart';

class AppLanguage {
  static const signin = "Login";
  static const relogin = "Please re-login to update your password";
  static const passUpdateSucess = "Pass updated uccessfully";
  static const emailDoesNotExist = "Email does not exist";
  static const search = "Search";
  static const close = "Close";
  static const alert = "Alert";
  static const confirmDelete = "Delete?";
  static const accountStatus = "Account status";
  static const none = "None";
  static const accountStateOrRegion = "Account State/Region";
  static const yourMotivator = "One of your motivators";
  static const confirmTheFollowing = "Confirm the following";
  static const muraImposed =  "Múra-Imposed";
  static const selfImposed = "Self-imposed";
  static const fullAccessOrPartial = "Full access or Partial Restriction";
  static const bool isFullAccess = false;
  static const fullAccess = "Full Access";
  static const restricted = "Restricted";
  static const verifyID = "Verify ID";
  static const continueText = "Continue";
  static const addressFinder = "Address finder";
  static const programLocationHint = "Program location or Drop pin";
  static const seshLocationHint = "Sesh location or Drop pin";
  static const pass = "Pass (optional)";
  static const inviteOnly = "Invite Only";
  static const signout = "Sign Out";
  static const start = "Start";
  static const failed = "Failed";
  static const select = "Select";
  static const newSesh = "New Sesh";
  static const edited = "Edited";
  static const customVirtualLinkCreated = "Custom virtual link created";
  static const virtualMuraFit = "virtual.mura.fit";
  static const customVirtualLinkCopied = "Custom virtual link copied";
  static const currentSesh = "Current Sesh ";
  static const findTheChat = "Find the chat";
  static const vnoteDeletedIn24Hrs = "Vnote will be deleted in 24hr";
  static const deleteQuestion = "Delete?";
  static const leaveQuestion = "Leave?";
  static const endQuestion = "End?";
  static const editQuestion = "Edit?";
  static const contactQuestion = "Contact?";
  static const duplicateQuestion = "Duplicate?";
  static const faveQuestion = "Fave?";
  static const unFaveQuestion = "Unfave?";
  static const reportQuestion = "Report?";
  static String chatDeletedMessage(ChatMessage chatMessage) {
    if (chatMessage.audio?.isNotBlank ?? false) {
      return "Vnote chat deleted";
    } else if (chatMessage.image?.isNotBlank ?? false) {
      return "Image chat deleted";
    } else if (chatMessage.pdfDocument?.isNotBlank ?? false) {
      return "PDF chat deleted";
    }
    return "Chat deleted";
  }
  static const imageDeleted = "Image deleted";
  static const forgotQuestion = "Forgot?";
  static const forgotPasswordTitle = "Forgot Password";
  static const forgotPassowrdInstructions =
      "Please enter the email address registered to your account and we’ll send you instructions to reset your pass";
  static const noAccount = "Sign up";
  static const iAttest = "I attest";
  static const iAttestMessage =
      'I attest that all the information provided so far are accurate and consistent with all my legal documents. These information will be used to verify your identity after account creation. I understand that Múra takes falsification or misrepresentation of identity as having the intent to commit fraud and will lead to immediate termination of my account, and barring of future attempts to ever sign up.';
  static const review = "Review";
  static const iAttestAuthorized =
      "I attest that I am authorized by the business to create this account";
  static const iAmAuthorized = "I am authorized";
  static const useAGeneralEmail =
      "Use a general email accessible by multiple people like fitness@yourbusiness.com";
  static const email = "Email";
  static const bell = "Bell";
  static const push = "Push";
  static const anyV = "AnyV";
  static const sms = "SMS";
  static const String note = "Note";
  static const notes =
      "Add a personalized message so the person knows it’s really\n from you.";
  static const uploadmedia = "Upload Media";
  static const BnA = "BnA (Before and After)";
  static const Golive = "Go Live";
  static const phoneNo = "Phone";
  static const joiningChannel = "Joining channel";
  static const password = "Pass";
  static const confirmPassword = "Confirm Password";
  static const awaitingClientPickup = "Awaiting client pickup";
  static const yourSpecialistIsJoining = "Your specialist is joining";
  static const submit = "Submit";
  static const aboutYouTitle = "About You";
  static const basicInfoTitle = "Basic Information";
  static const startingGoal = "Starting Goal";
  static const setYourGoalsInstructions =
      "We have set a simple goal for you; one that most experts agree is foundational. You can edit, delete and create new goals on your profile";
  static const business = "Business";
  static const trainer = "Trainer";
  static const family = "Family";
  static const individual = "Individual";
  static const expert = "Expert";
  static const selectAccountType = "Account type";
  static const businessDesc =
      "Includes companies (like gyms and studios), institutions (like school recreation centers) or organizations that carry at least two experts and/or trainers, and have a physical location. Choose Expert or Trainer instead if you do not meet these criterions. You can add a B-account later as you grow. You must be authorized by your business and be a team member of the head office to create this account type.";
  static const trainerDesc =
      "For all fitness instructors, athletic and personal trainers in fitness, sports and medical fields. Similar to Experts, Trainers can have both their own programs and ones tied to other businesses (like a pilates studio or pet training center) they work for. Those who are not licensed or certified must include a disclaimer in their programs.";
  static const familyDesc =
      "For experts, individuals or trainers wanting to get active with their family. You'll be able to set both a personal and family goal. Only one adult family member needs to create an F-account.";
  static const individualDesc = "For anyone who is not an Expert or a Trainer.";
  static const expertDesc =
      "Your primary role is to teach, treat or consult, under one or more of these categories: fitness, sports, medicine, nutrition and wellness. Experts include, but not limited to, current or retired athletes/coaches, meal planners, therapists, ASMRtists, doulas, many forms of specialists and so on. Those who are not certified or licensed must include a disclaimer in their programs.";
  static const defaultGoal = "Staying Active";
  static const default5kGoal = "Train for a 5k";
  static const defaultMarathonGoal = "Train for a Marathon";
  static const defaultActionStep1 = "walk";
  static const defaultActionStep2 = "plank";
  static const defaultActionStep3 = "squats";
  static const defaultActionStep4 = "water";
  static const default5kActionStep = "run";
  static const defaultMarathonActionStep = "run";
  static const subscriptions = "Subscriptions";
  static const currentPrograms = "Current programs";
  static const dormancyperiod = "Dormancy period";
  static const dormancyperiodSubTitle = "days > weeks > months since insert date";
  static const charge = "Charge";
  static const preferredPaymentPayout = "(hint) Preferred payment and payout";
  static const makeThisMy = "Make this my…";
  static const nickNameCard = "Nickname this card";
  static const deleteButtonAppearsWhen = "Delete button appear after all info is entered (if one is both payment/payout, must delete to use bank/others)";
  static const chargeSubTitle = "10% based on ‘’’insert #” served and “insert name of rating” rating (latter starts to show up after 1k served)";
  static const reEnterTheNumber = "Re-enter the number";
  static const preferredPayment = "Preferred Payment";
  static const nickNameThisBank  = "Nickname this bank";
  static const  preferredPaymentSaved = "Preferred payment/payout saved toast";
  static const addAnotherBank = "Add another Bank, card, others (for B)";
  static const fee = "Fee";
  static const feeSubTitle = "\$0 (applies to BET when they dispute eval or anyone when payment is declined\n - Insert date / type of fee / total amount in list form (ex. 05/24/2022  Dispute \$25\n- Types of additional fees; Dispute, Card Decline, Dormancy";
  static const suggestedGoals = "Suggested Goals:";
  static const preferredPaymentMethod = "Preferred Payment Method";
  static const preferredPaymentMethodSubTitle = "Insert all ACH, CC, Stripe, Paypal, WU payment method Option, same as preferred preferred payout";
  static const goalPu5k =
      "This should take 6 weeks minimum, 4 days a week. $editThisGoalOnYourProfile";
  static const goalPuMarathon =
      "This should take 10 weeks minimum, 5 days a week. $editThisGoalOnYourProfile";
  static const editThisGoalOnYourProfile =
      "You can edit this goal and its action steps on your profile.";
  static const alreadyHaveThreeGoals =
      "You already have the maximum of 3 goals. You will have to remove a goal before adding another.";
  static const gotIt = "Got it";
  static const addActionStep = "Add an Action Step";
  static const currentActionStep = "Current AS";
  static const newActionStep = "New AS";
  static const programAS = "Program AS";
  static const clientsAS = "Client's AS";
  static const client = "Client";
  static const unit = "Unit";
  static const noUnit = "No unit";
  static const timeSecs = "Time (secs)";
  static const timeMins = "Time (mins)";
  static const timeHrs = "Time (hrs)";
  static const timeUnits = [timeSecs, timeMins, timeHrs];
  static const distance = "Distance";
  static const currentTime = "Current time: ";
  static const arrival = "Arrival";
  static const travelTime = "Travel time";
  static const distanceKm = "Distance (km)";
  static const distanceMi = "Distance (mi)";
  static const distanceUnits = [distanceKm, distanceMi];
  static var distanceTimeUnits = distanceUnits + timeUnits;
  static const selectAnAS = "Select an AS";
  static const go = "Go";
  static const headedToLocation = "Headed to Location";
  static const height = "Height";
  static const weight = "Weight";
  static const weightG = "Weight (g)";
  static const weightKg = "Weight (kg)";
  static const weightLbs = "Weight (lbs)";
  static const volumeOz = "Volume (oz)";
  static const volumeL = "Volume (l)";
  static const calorieKcal = "Calorie (kcal)";
  static const amount = "Amount";
  static const actionStepUnits = [
    timeSecs,
    timeMins,
    timeHrs,
    distanceKm,
    distanceMi,
    weightG,
    weightKg,
    weightLbs,
    volumeOz,
    volumeL,
    calorieKcal,
    amount
  ];
  static const addEditGoal = "Add/Edit a Goal";
  static const firstName = "First Name";
  static const nameOf = "Name of";
  static const abbreviatedName = "Abbreviated Name (Ex: EMU)";
  static const subName = "Sub-name (Ex: Campus Recreation)";
  static const slogan = "Slogan";
  static const officePhone = "Office Phone Number";
  static const phone = "Phone";
  static const mainOfficeAddress = "Main Office Address";
  static const middleInitial = "M.I.";
  static const lastName = "Last Name";
  static const age = "Age";
  static const ages = "Ages";
  static const account = "Your Account";
  static const privacy = "Privacy";
  static const help = "Help";
  static const phoneNoFull = "Phone Number";
  static const passwordShort = "Passcode";
  static const track = "Track";
  static const asTracking = "AS tracking in progress";
  static const pchat = "Pchat";
  static const village = "Village";
  static const flexOnMyPosts = "Flex to my post";
  static const responsesToMyPost = "Responses to my post";
  static const repliesToMyResponse = "Replies to my response";
  static const bcastsToMyPost = "Bcasts to my post";
  static const newFollower = "New follower";
  static const motivatorRequest = "Motivator request";
  static const needsMotivation = "Needs motivation";
  static const asDayReminder = "AS day reminder";
  static const upcomingSPAL20 = "Upcoming (s/p -AL20)";
  static const upcoming = "Upcoming";
  static const commentOnMyBlog = "Comment on my blog";
  static const questionOnMyBlog = "Question on my blog";
  static const replyToMyBlogResponse = "Reply to my blog response";
  static const bcastsMyBlog = "Bcasts my blog";
  static const commentOnMyVideo = "Comment on my video";
  static const questionOnMyVideo = "Question on my video";
  static const repliesToMyVideoResponse = "Replies to my video response";
  static const bcastsMyVideo = "Bcasts my video";
  static const newClientInMyProgram = "New client in my program";
  static const etSendsPlanForYourGoal = "ET sends plan for your goal";
  static const chatFromSesh = "Chat from sesh";
  static const chatFromProgram = "Chat from program";
  static const videoAddedToProgram = "Video added to program";
  static const blogAddedToProgram = "Blog added to program";
  static const seshInvitation = "Sesh invitation";
  static const programInvitation = "Program invitation";
  static const infoTextFromSesh = "Info text from sesh";
  static const infoTextFromProgram = "Info text from program";
  static const chatFromPchat = "Chat from pchat";
  static const canSeeMyAS = "Can see my AS";
  static const canSeeMyUpcoming = "Can see my Upcoming";
  static const canSeeMotivatorFollowerList = "Can see motivator/follower list";
  static const canInitiatePChat = "Can initiate a pchat (which also means the ability to contact me before joining a program)";

  static const pad = "Pad";
  static const profile = "Profile";
  static const alerts = "Alerts";
  static const purse = "Purse";
  static const policy = "Policy";
  static const policies = "Policies";
  static const qnA = "QnA";
  static const accountTypes = "Account Types";
  static const accountType = "Account Type";
  static const tour = "Tour";
  static const limitVillagers = "Limits";
  static const billingandFees = "Billing and Fees";
  static const bankDetails = "Bank Details";
  static const paymentSubscriptionAndFees = "Payment, Subscription & Fees";
  static const historyCompleted = "History - completed";
  static const locationAndLang = "Location & Lang";
  static const reportGauge = "Report Gauge";
  static const acceptingBelievers = "Accepting Believers";
  static const notAcceptingbelievers = "Not Accepting believers";
  static const profileView = "Profile view";
  static const notAcceptingbelieversWarning = "Not accepting believers";
  static const notAcceptingMotivatorRequestsWarning =
      "Not accepting motivator requests";
  static const preferencesUpdated = "Preferences updated";
  static const acceptingMotivatorRequests = "Accepting Motivator Requests";
  static const onlyMotivatorsAndFollowersCanSeeAS = "Only motivators and followers can see your AS";
  static const onlyMotivatorsCanSeeUpcoming = "Only motivators can see your Upcoming";
  static const onlyMotivatorsAndFollowersCanSeeMotivatorFollowerList = "Only motivators and followers can see who is on your motivator/follower list";
  static const followsComeInAsRequest = "Although anyone can still believe in you, similar to motivator requests, your believers will now come in as a request as opposed to an automatic follow.";
  static const publicPrivacyDisabled = "Public privacy all disabled & greyed";
  static const notAcceptingMotivatorInvites = "Not Accepting Motivator Invites";
  static const privateAccount = "Private account";
  static const begin = "Begin";
  static const todayAS = "Today's AS";
  static const monAS = "Mon's AS";
  static const tueAS = "Tue's AS";
  static const wedAS = "Wed's AS";
  static const thurAS = "Thur's AS";
  static const friAS = "Fri's AS";
  static const satAS = "Sat's AS";
  static const sunAS = "Sun's AS";
  static const pause = "Pause";
  static const resume = "Resume";
  static const seek = "Seek";
  static const stop = "Stop";
  static const bcastRoute = "Bcast with Route";
  static const bcastWPhoto = "Bcast w/ Photo";
  static const takePhoto = "Take a Photo";
  static const recordVideo = "Record a Video";
  static const photoFromCameraRoll = "Use Camera Roll";
  static const from = "from";
  static const grpAvg = "GRP AVG: ";
  static const exit = "Exit";
  static const time = "Time";
  static const timeUnit = "sec";
  static const distanceTrackCard = "Distance";
  static const distanceImperialUnit = "mi";
  static const distanceMetricUnit = "km";
  static const speedTrackCard = "AVG Speed";
  static const speedImperialUnit = "mph";
  static const speedMetricUnit = "km/h";
  static const elevationTrackCard = "Elevation";
  static const elevationImperialUnit = "mi";
  static const elevationMetricUnit = "km";
  static const paceUnit = "steps";
  static const heartRateUnit = "bpm";
  static const caloriesUnit = "kJ";
  static const distanceImperial = "Distance (mi)";
  static const distanceMetric = "Distance (km)";
  static const speedImperial = "Speed (mph)";
  static const speedMetric = "Speed (km/h)";
  static const elevationImperial = "Elevation (mi)";
  static const elevationMetric = "Elevation (km)";
  static const pace = "Pace (steps)";
  static const paceTrackCard = "Pace";
  static const calories = "Calories";
  static const heartRateTrackCard = "AVG Heart Rate";
  static const heartRate = "Heart Rate (bpm)";
  static const all = "All";
  static const month = "Month";
  static const starred = "Starred";
  static const inquery = "Inquiry";
  static const muraChatTitle = "Múra";
  static const muraDefaultChat =
      "Hi! Feel free to chat with us, (the Mura Team) via this chat room.";
  static const youremovedyourselffromthispchat =
      'You removed yourself from this pchat';
  static const youbeenremovedfromthispchat =
      "You have been removed from this pchat";
  static const enterMessage = "Type a new message";
  static const recordingVnote = 'Recording Vnote...';
  static const vnoteRecorded = 'Vnote Recorded';
  static const pdfAttached = "PDF attached";
  static const imageAttached = "Image attached";
  static const mustAddTextToSend = "Must add text to send";
  static const believers = "Believers";
  static const believer = "Believer";
  static const believing = "Believing";
  static const believed = "Believed";
  static const String accessWasUpdated = "Access was updated";
  static const villagerbelieved = "Villager believed";
  static const removed = "Removed";
  static const unRequested = "Unrequested";
  static const motivators = "Motivators";
  static const motivating = "Motivating";
  static const chief = "C H I E F";
  static const support = "SUPPORT";
  static const goals = "Goals";
  static const specialists = "Specialists";
  static const goalListTitle = "List";
  static const goalListCalendar = "Calendar";
  static const goalListSaved = "Saved";
  static const upcomingSesh = "Sesh";
  static const unavailable = "Currently unavailable - testing";
  static const upcomingProgram = "Program";
  static const upcomingStarred = "Starred";
  static const faves = "Faves";
  static const away = "away";
  static const mode = "Mode";
  static const nearest = "Nearest";
  static const soonest = "Soonest";
  static const shortest = "Shortest";
  static const folks = "Folks";
  static const villagers = "Villagers";
  static const villager = "Villager";
  static const personal = "Personal";
  static const oneOnOne = "One on one";
  static const moreThanOne = "More than one";
  static const inGym = "In-gym";
  static const In = "in";
  static const inPerson = "In-person";
  static const inPool = "In-pool";
  static const inStudio = "In-studio";
  static const isOutdoors = "Outdoors";
  static const isOnField = "On-field";
  static const isIndoors = "Indoors";
  static const homeVisit = "Home/Work visit";
  static const onCourt = "On-court";
  static const availability = "Avail";
  static const availabilityString = "Availability";
  static const timeTag = "Time";
  static const location = "Location";
  static const loc = "Loc";
  static const activityLocation = "Activity Location";
  static const settings = "Settings";
  static const yours = "Yours";
  static const faved = "Faved";
  static const hut = "Hut";
  static const notifications = "Notifications";
  static const allNotification = "All";
  static const markAsRead = "Mark All As Read";
  static const requests = "Requests";
  static const startTime = "Start time";
  static const starts = "Starts";
  static const youAreLate = "You're late";
  static const started = "Started";
  static const sendLater = 'Send Later';
  static const endTime = "End time";
  static const recurring = "Recurring";
  static const focus = "Focus";
  static const enterFocus = "Enter focus";
  static const focusPromptProgram =
      "These are searchable words or phrases that describe this program. Separate multiple with a comma.";
  static const focusPromptSesh =
      "These are searchable words or phrases that describe this sesh. Separate multiple with a comma.";
  static const participants = "Folks";
  static const estTime = "est time";
  static const ends = "Ends";
  static const join = "Join";
  static const cont = "Continue";
  static const enter = "Enter";
  static const draft = "Draft";
  static const seeMore = "See More";
  static const seeLess = "See Less";
  static const respond = "Respond";
  static const searchPrompt = "Search";
  static const searchHints = [
    'Search "5K Run"',
    'Search "Biking"',
    'Search "Community walk"',
    'Search "Family walk"',
    'Search "Football"',
    'Search "Health talk"',
    'Search "Jog"',
    'Search "Park pilates"',
    'Search "Run"',
    'Search "Skating"',
    'Search "Swim practice"',
    'Search "Virtual meditation"',
    'Search "Jump rope"',
    'Search "Support group"'
  ];
  static const advancedFilters = "Advanced Filters";
  static const load = "Load";
  static const route = "Route";
  static const dash = "Dash";
  static const study = "Study";
  static const videos = "Videos";
  static const video = "Video";
  static const videoLowerCase = "video";
  static const rts = "Evals";
  static const rt = "Eval";
  static const leanNegative = "Lean Negative";
  static const negative = "Negative";
  static const neutral = "Neutral";
  static const leanPositive = "Lean Positive";
  static const positive = "Positive";
  static const eval = "Eval";
  static const home = "Home";
  static const seshTrack = "Sesh Track";
  static const programTrack = "Program Track";
  static const seshChat = "Sesh Chat";
  static const programChat = "Program Chat";
  static const accountCapital = "Account";
  static const dollarSign = "\$";

  static const gender = "Sex";
  static const programs = "Programs";
  static const program = "Program";
  static const philosophy = "Philosophy";
  static const defaultPhilosophy =
      "I believe in helping people reach their God-given potential by motivating them towards achievement";
  static const experience = "Experience";
  static const trained = "Trained";
  static const helped = "Helped";
  static const served = "Served";
  static const average = "Average";
  static const stack = "Stack";
  static const leanRating = "Lean Rating";

  static const upload = "Upload";
  static const vanish = "Vanish";
  static const disbelieve = "Disbelieve";
  static const bna = "Before and after entries";
  static const noVideoFound = "No video found";
  static const noStudyFound = "No study found";
  static const youHaventCreatedAProgram = "You haven't created a program";
  static const youHaventCreatedASesh = "You haven't created a sesh";
  static const noProgramPublished = "No program published";
  static const noSeshPublished = "No sesh published";
  static const youHaventUploadedAVideo = "You haven't uploaded a video";
  static const youHaventCreatedAStudy = "You haven't created a study";
  static const noResultFound = "No result found";

  static const specialistHasntCreatedAStudy = "Specialist hasn't created a study";
  static const specialistHasntUploadedAVideo =
      "Specialist hasn't uploaded a video";

  static const folderIsEmpty = "Folder is empty";

  static const noSeshFound = "No sesh found";
  static const youGottenYourFirstEval = "You haven't gotten your first eval";
  static const noEvalsYet = "No evals yet";
  static const applyDifferentFilterByUsingSearchbox =
      "Apply a different filter by using the search box";
  static const noProgramFound = "No program found";
  static const bcasthint = "Add something here";
  static const bcasttitle = "Add to your post before bcasting";
  static const bcastovillage = "Bcast to village";
  static const recent = "Recent";
  static const helpful = "Helpful";
  static const unhelpful = "Unhelpful";
  static const viewed = "Viewed";
  static const readers = "Readers";
  static const incoming = "Incoming";
  static const most = "Most";
  static const mostRecent = "Most Recent";
  static const mostHelpful = "Most Helpful";
  static const reviewTagPrompt = "max 140 character";
  static const post = "Post";
  static const disputeReview = "Dispute?";
  static const helpfulReview = "Helpful";

  static const dummyText =
      "Lorem Ipsum is simply dummy text of the printing and typesetting industry. Lorem Ipsum has been the industry's standard dummy text ever since the 1500s, when an unknown printer took a galley of type and scrambled it to make a type specimen book. It has survived not only five centuries, but also the leap into electronic typesetting, remaining essentially unchanged. It was popularised in the 1960s with the release of Letraset sheets containing Lorem Ipsum passages, and more recently with desktop publishing software like Aldus PageMaker including versions of Lorem Ipsum.\n\n";
  static const seePrograms = "See Programs";
  static const trainers = "Trainers";
  static const members = "Members";
  static const branch = "Branch";

  // Input field errors
  static const specialityError = "Must add one specialty";
  static const experienceDateError = "Must include experience since date";
  static const areaCodeDisabled =
      "Based in country and area code cannot be different";
  static const emptyFieldError = "This can't be empty";
  static const inValidEntry = "Invalid Entry";
  static const mustHavePreDegree = "Must have a prerequisite degree";
  static const emptyVerificationCode = 'Enter the verification code.';
  static const emptyPasswordError = "Enter a password";
  static const wrongPassword = "Wrong password provided for that user.";
  static const passwordDoesNotMatch = "Does not match password entered above.";
  static const notNumError = "Invalid";
  static const pinMatchError = "Incorrect match. Try again";
  static const fieldsDoesNotMatch = "Incorrect match";
  static const incorrectCode = "Incorrect code";
  static const firstLastNameMatch = "Must match your legal IDs and licenses";
  static const middleNameMatch =
      "First letter of your middle or second name if any";
  static const sixDigitsError = "Enter 6 digits";
  static const invalidAgeError = "> 18";
  static const invalidSexError = "M or F";
  static const emptyFirstNameField = "Enter your first name";
  static const emptyoffuceField = "Enter an office address";
  static const emptyAbbreviatedField = "Eneter an abbreviated name";
  static const emptySubNameField = "Enter a sub name";
  static const emptySloganField = "Enter a slogan";
  static const emptyBusinessNameField = "Enter a business";
  static const emptyCityCountryField = "Select a city and country";
  static const confirmPasswordError = "Passwords do not match";
  static const emptyLastNameField = "Enter your last name";
  static const emptySexField = "Enter your Sex";
  static const emptyAgeError = "Enter your age";
  static const emptyPhoneError = "Enter a phone number";
  static const invalidPhoneError = "Enter a valid phone number";
  static const emptyPinError = "Enter a valid pin";
  static const emptyEmailError = "Enter an email address";
  static const invalidEmailError = "Enter a valid email address";
  static const alreadyInUseEmailError = "Email is already in use";
  static const emailAndPassEmpty = "Email and pass fields are empty";
  static const phoneAndPassEmpty = "Phone and pass fields are empty";
  static const emailOrPassEmpty = "Email or Pass field is empty";
  static const phoneOrPassEmpty = "Phone or Pass field is empty";
  static const alreadyInUsePhoneError = "Phone number is already in use";
  static const shortPasswordError = "Pass too short";
  static const noNumPasswordError = "Pass must contain 1 number";
  static const noSymbolPasswordError = "Pass must contain 1 symbol";
  static const noUpperCaseError = "Pass must contain 1 uppercase letter";
  static const noLowerCaseError = "Pass must contain 1 lowercase letter";
  static const middleInitialError = "Middle initial should be 1 letter";
  static const institutionMustBe1 = "Institution must have only 1";
  static const pleaseFillOutAllFields = "Please fill out all fields";
  static const pleaseProvideAGroupName = "Please provide a group name";
  static const pleaseGrantAllPermissions = "Please grant all permissions";

  // Additional info page
  static const expertTypeHint = "Type e.g. Physical Therapist";
  static const businessTypeHint = "Type e.g. Company";
  static const areaOfSpecialty = "Areas of Specialty";
  static const dance = "Dance";
  static const olympicWeighlifting = "Olympic Weightlifting";
  static const volleyball = "Volleyball";
  static const yoga = "Yoga";
  static const strengthConditioning = "Strength & Conditioning";
  static const aquatic = "Aquatic";
  static const triathlon = "Triathlon";
  static const gymnastics = "Gymnastics";
  static const plyometrics = "Plyometrics";
  static const specialOlderPopulations = "Special or Older Populations";
  static const String aaai = "AAAI";
  static const String aaap = "AAAP";
  static const String aanpcb = "AANPCB";
  static const String ab = "AB";
  static const String abam = "ABAM";
  static const String abfm = "ABFM";
  static const String abim = "ABIM";
  static const String iNELDA = "INELDA";
  static const String cPDTKA ="CPDT-KA";
  static const String certifiedProfessionalDogTrainer = "Certified Professional Dog Trainer (Knowledge Assessed)";
  static const String internationalEndOfLifeDoulaAssociation = "International End of Life Doula Association";
  static const String abns = "ABNS";
  static const String abos = "ABOS";
  static const String abpmr = "ABPMR";
  static const String abpts = "ABPTS";
  static const String abs = "ABS";
  static const String ace = "ACE";
  static const String acsfC3 = "ACSF-C3";
  static const String acsfC4 = "ACSF-C4";
  static const String acsm = "ACSM";
  static const String aCTION = "ACTION";
  static const String aea = "AEA";
  static const String afaC3 = "AFA-C3";
  static const String afaC4 = "AFA-C4";
  static const String afaa = "AFAA";
  static const String afpa = "AFPA";
  static const String aifC3 = "AIF-C3";
  static const String aifC4 = "AIF-C4";
  static const String ancc = "ANCC";
  static const String apte = "APTE";
  static const String arc = "ARC";
  static const String asca = "ASCA";
  static const String asfa = "ASFA";
  static const String ba = "BA";
  static const String bodi = "BODi";
  static const String btfL1 = "BTF-L1";
  static const String btfL2 = "BTF-L2";
  static const String btfL3 = "BTF-L3";
  static const String cfL1 = "CF-L1";
  static const String cfL2 = "CF-L2";
  static const String cfL3 = "CF-L3";
  static const String cfL4 = "CF-L4";
  static const String cfp = "CFP";
  static const String cfsc = "CFSC";
  static const String chfiC3 = "CHFI-C3";
  static const String chfiC4 = "CHFI-C4";
  static const String cimspa = "CIMSPA";
  static const String cptn = "CPTN";
  static const String cscca = "CSCCa";
  static const String cscs = "CSCS";
  static const String csep = "CSEP";
  static const String eif = "EIF";
  static const String ekfa = "EKFA";
  static const String eqfL1 = "EQF-L1";
  static const String eqfL2 = "EQF-L2";
  static const String eqfL3 = "EQF-L3";
  static const String eqfL4 = "EQF-L4";
  static const String eqfL5 = "EQF-L5";
  static const String eqfL6 = "EQF-L6";
  static const String eqfL7 = "EQF-L7";
  static const String eqfL8 = "EQF-L8";
  static const String ereps = "EREPS";
  static const String fm = "FM";
  static const String fms = "FMS";
  static const String ggs = "GGS";
  static const String hfe = "HFE";
  static const String ifpa = "IFPA";
  static const String isma = "ISMA";
  static const String issa = "ISSA";
  static const String lm = "LM";
  static const String mda = "MDA";
  static const String mf = "MF";
  static const String mnu = "MNU";
  static const String nasm = "NASM";
  static const String nata = "NATA";
  static const String nccp = "NCCP";
  static const String nccpt = "NCCPT";
  static const String ncsf = "NCSF";
  static const String neta = "NETA";
  static const String nfpt = "NFPT";
  static const String npti = "NPTI";
  static const String nsca = "NSCA";
  static const String onfitC3 = "Onfit-C3";
  static const String onfitC4 = "Onfit-C4";
  static const String pces = "PCES";
  static const String pct = "PCT";
  static const String pn = "Pn";
  static const String ptaC3 = "PTA-C3";
  static const String ptaC4 = "PTA-C4";
  static const String refit = "REFIT";
  static const String rn = "RN";
  static const String rrca = "RRCA";
  static const String ryt200 = "RYT 200";
  static const String ryt300 = "RYT 300";
  static const String ryt500 = "RYT 500";
  static const String schwinn = "Schwinn";
  static const String scw = "SCW";
  static const String spra = "SPRA";
  static const String ss = "SS";
  static const String trx = "TRX";
  static const String uefaPro = "UEFA Pro";
  static const String uefaA = "UEFA-A";
  static const String uefaB = "UEFA-B";
  static const String uefaC = "UEFA-C";
  static const String uefaEya = "UEFA-EYA";
  static const String uefaFb = "UEFA-FB";
  static const String uefaGa = "UEFA-GA";
  static const String uefaGb = "UEFA-GB";
  static const String uefaYb = "UEFA-YB";
  static const String wowsaL1 = "WOWSA-L1";
  static const String wowsaL2 = "WOWSA-L2";
  static const String wowsaL3 = "WOWSA-L3";
  static const String wowsaL4 = "WOWSA-L4";
  static const String yogaFit = "YogaFit";
  static const String zumba = "Zumba";

  static const String americanAerobicAssociationInternational =
      "American Aerobic Association International";
  static const String americanAcademyOfAddictionPsychiatry =
      "American Academy of Addiction Psychiatry";
  static const String
      americanAssociationOfNursePractitionersCertificationBoard =
      "American Association of Nurse Practitioners Certification Board";
  static const String aquaBarre = "Aqua Barre";
  static const String americanBoardOfAddictionMedicine =
      "American Board of Addiction Medicine";
  static const String americanBoardOfFamilyMedicine =
      "American Board of Family Medicine";
  static const String americanBoardOfInternalMedicine =
      "American Board of Internal Medicine";
  static const String americanBoardOfNeurologicalSurgeons =
      "American Board of Neurological Surgeons";
  static const String americanBoardOfOrthopaedicSurgery =
      "American Board of Orthopaedic Surgery";
  static const String americanBoardOfPhysicalMedicineAndRehabilitation =
      "American Board of Physical Medicine and Rehabilitation";
  static const String americanBoardOfPhysicalTherapySpecialties =
      "American Board of Physical Therapy Specialties";
  static const String americanBoardOfSurgery = "American Board of Surgery";
  static const String americanCouncilOnExercise =
      "American Council on Exercise";
  static const String australianCollegeOfSportAndFitnessCertificateIII =
      "Australian College of Sport and Fitness (Certificate III)";
  static const String australianCollegeOfSportAndFitnessCertificateIV =
      "Australian College of Sport and Fitness (Certificate IV)";
  static const String americanCollegeOfSportsMedicine =
      "American College of Sports Medicine";
  static const String aquaticExerciseAssociation =
      "Aquatic Exercise Association";
  static const String australianFitnessAcademyCertificateIII =
      "Australian Fitness Academy (Certificate III)";
  static const String australianFitnessAcademyCertificateIV =
      "Australian Fitness Academy (Certificate IV)";
  static const String athleticsAndFitnessAssociationOfAmerica =
      "Athletics and Fitness Association of America";
  static const String americanFitnessProfessionalsAndAssociates =
      "American Fitness Professionals & Associates";
  static const String australianInstituteOfFitnessCertificateIII =
      "Australian Institute of Fitness (Certificate III)";
  static const String australianInstituteOfFitnessCertificateIV =
      "Australian Institute of Fitness (Certificate IV)";
  static const String americanNursesCredentialingCenter =
      "American Nurses Credentialing Center";
  static const String academyOfAppliedPersonalTrainingEducation =
      "Academy of Applied Personal Training Education";
  static const String americanRedCross = "American Red Cross";
  static const String americanSwimmingCoachesAssociation =
      "American Swimming Coaches Association";
  static const String americanSportsAndFitnessAssociation =
      "American Sports and Fitness Association";
  static const String barreAbove = "Barre Above";
  static const String formerlyBeachbody = "formerly Beachbody";
  static const String britishTriathlonFederationLevelOne =
      "British Triathlon Federation Level One";
  static const String britishTriathlonFederationLevelTwo =
      "British Triathlon Federation Level Two";
  static const String britishTriathlonFederationLevelThree =
      "British Triathlon Federation Level Three";
  static const String crossFitLevelOne = "CrossFit Level One";
  static const String crossFitLevelTwo = "CrossFit Level Two";
  static const String crossFitLevelThree = "CrossFit Level Three";
  static const String crossFitLevelFour = "CrossFit Level Four";
  static const String canfitproPersonalTrainingSpecialist =
      "Canfitpro Personal Training Specialist";
  static const String certifiedFunctionalStrengthCoach =
      "Certified Functional Strength Coach";
  static const String cleanHealthFitnessInstituteCertificateIII =
      "Clean Health Fitness Institute (Certificate III)";
  static const String cleanHealthFitnessInstituteCertificateIV =
      "Clean Health Fitness Institute (Certificate IV)";
  static const String
      charteredInstituteForTheManagementOfSportAndPhysicalActivity =
      "Chartered Institute for the Management of Sport and Physical Activity";
  static const String certifiedProfessionalTrainersNetwork =
      "Certified Professional Trainer’s Network";
  static const String collegiateStrengthAndConditioningCoachesAssociation =
      "Collegiate Strength and Conditioning Coaches Association";
  static const String certifiedStrengthAndConditioningSpecialists =
      "Certified Strength and Conditioning Specialists";
  static const String canadianSocietyOfExercisePhysiology =
      "Canadian Society of Exercise Physiology";
  static const String europeanInstituteOfFitness =
      "European Institute of Fitness";
  static const String energyKettlebellFitnessAcademy =
      "Energy Kettlebell Fitness Academy";
  static const String europeanQualificationFrameworkLevelOne =
      "European Qualification Framework Level One";
  static const String europeanQualificationFrameworkLevelTwo =
      "European Qualification Framework Level Two";
  static const String europeanQualificationFrameworkLevelThree =
      "European Qualification Framework Level Three";
  static const String europeanQualificationFrameworkLevelFour =
      "European Qualification Framework Level Four";
  static const String europeanQualificationFrameworkLevelFive =
      "European Qualification Framework Level Five";
  static const String europeanQualificationFrameworkLevelSix =
      "European Qualification Framework Level Six";
  static const String europeanQualificationFrameworkLevelSeven =
      "European Qualification Framework Level Seven";
  static const String europeanQualificationFrameworkLevelEight =
      "European Qualification Framework Level Eight";
  static const String europeanRegisterOfExerciseProfessionals =
      "European Register of Exercise Professionals";
  static const String fitnessMentors = "Fitness Mentors";
  static const String functionalMovementSystems = "Functional Movement Systems";
  static const String girlsGoneStrong = "Girls Gone Strong";
  static const String healthAndFitnessEducation =
      "Health and Fitness Education";
  static const String humanNutrition = "Human Nutrition";
  static const String biologicalSciences = "Biological sciences";
  static const addictionStudies = "Addiction studies";
  static const String epidemiologicalScience = "Epidemiological science";
  static const String medicalEducation =
      "Medical Education and Research Center";
  static const String midwestOrt = "Midwest Orthopaedics";
  static const String internationalFitnessProfessionalsAssociation =
      "International Fitness Professionals Association";
  static const String internationalSportsMedicineAssociation =
      "International Sports Medicine Association";
  static const String internationalSportsSciencesAssociation =
      "International Sports Sciences Association";
  static const String lesMillsBodypump = "Les Mills Bodypump";
  static const String madDoggAlthletics = "MadDogg Althletics";
  static const String mixxedfit = "Mixxedfit";
  static const String macNutritionUni = "Mac-Nutrition Uni";
  static const String nationalAcademyOfSportsMedicine =
      "National Academy of Sports Medicine";
  static const String nationalAthleticTrainersAssociation =
      "National Athletic Trainers' Association";
  static const String nationalCoachingCertificationProgram =
      "National Coaching Certification Program";
  static const String nationalCouncilForCertifiedPersonalTrainers =
      "National Council for Certified Personal Trainers";
  static const String nationalCouncilOnStrengthAndFitness =
      "National Council on Strength and Fitness";
  static const String nationalExerciseTrainersAssociation =
      "National Exercise Trainers Association";
  static const String nationalFederationOfPersonalTrainer =
      "National Federation of Personal Trainer";
  static const String nationalPersonalTrainingInstitute =
      "National Personal Training Institute";
  static const String nationalStrengthAndConditioningAssociation =
      "National Strength and Conditioning Association";
  static const String onfitTrainingCollegeCertificateIII =
      "Onfit Training College (Certificate III)";
  static const String onfitTrainingCollegeCertificateIV =
      "Onfit Training College (Certificate IV)";
  static const String pregnancyAndPostpartumCorrectiveExerciseSpecialist =
      "Pregnancy and Postpartum Corrective Exercise Specialist";
  static const String patientCareTechnician = "Patient Care Technician";
  static const String precisionNutrition = "Precision Nutrition";
  static const String personalTrainingAcademyGlobalCertificateIII =
      "Personal Training Academy Global (Certificate III)";
  static const String personalTrainingAcademyGlobalCertificateIV =
      "Personal Training Academy Global (Certificate IV)";
  static const String refitRevolution = "REFIT Revolution";
  static const String registeredNurse = "Registered Nurse";
  static const String roadRunnersClubOfAmerica = "Road Runners Club of America";
  static const String registeredYogaTraining200Hour =
      "Registered Yoga Training-200 Hour";
  static const String registeredYogaTraining300Hour =
      "Registered Yoga Training-300 Hour";
  static const String registeredYogaTraining500Hour =
      "Registered Yoga Training-500 Hour";
  static const String schwinnIndoorCycling = "Schwinn Indoor Cycling";
  static const String sarasCityWorkoutFitnessEducation =
      "Sara's City Workout Fitness Education";
  static const String saskatchewanParksAndRecreationAssociation =
      "Saskatchewan Parks and Recreation Association";
  static const String silverSneakers = "SilverSneakers";
  static const String totalResistanceExercise = "Total Resistance Exercise";
  static const String unionOfEuropeanFootballAssociationsProDiploma =
      "Union of European Football Associations (Pro Diploma)";
  static const String unionOfEuropeanFootballAssociationsADiploma =
      "Union of European Football Associations (A Diploma)";
  static const String unionOfEuropeanFootballAssociationsBDiploma =
      "Union of European Football Associations (B Diploma)";
  static const String unionOfEuropeanFootballAssociationsCDiploma =
      "Union of European Football Associations (C Diploma)";
  static const String unionOfEuropeanFootballAssociationsEliteYouthA =
      "Union of European Football Associations (Elite Youth A)";
  static const String unionOfEuropeanFootballAssociationsFutsalB =
      "Union of European Football Associations (Futsal B)";
  static const String unionOfEuropeanFootballAssociationsGoalkeeperA =
      "Union of European Football Associations (Goalkeeper A)";
  static const String unionOfEuropeanFootballAssociationsGoalkeeperB =
      "Union of European Football Associations (Goalkeeper B)";
  static const String unionOfEuropeanFootballAssociationsYouthB =
      "Union of European Football Associations (Youth B)";
  static const String worldOpenWaterSwimmingAssociationLevelOne =
      "World Open Water Swimming Association Level One";
  static const String worldOpenWaterSwimmingAssociationLevelTwo =
      "World Open Water Swimming Association Level Two";
  static const String worldOpenWaterSwimmingAssociationLevelThree =
      "World Open Water Swimming Association Level Three";
  static const String worldOpenWaterSwimmingAssociationLevelFour =
      "World Open Water Swimming Association Level Four";
  static const String cPDT = "CPDT-KSA";
  static const String certifiedProfessionalDogTrainerKS = " Certified Professional Dog Trainer (Knowledge & Skill Assessed)";
  static const String cCRT  ="CCRT ";
  static const String certifiedCanineRehabilitationTherapist = "Certified Canine Rehabilitation Therapist";
  static const String cDBC ="CDBC ";
  static const String certifiedDogBehaviorConsultant = "Certified Dog Behavior Consultant";

  static const String bank = "Bank";
  static const String actualName = "Actual name: ";
  static const String card = "Card";
  static const String cardHint = "Card #";
  static const String accountHint = "Account#";
  static const String routingHint = "Routing#";
  static const String dateHint = "MM YYYY";
  static const String cvv = "CVV";
  static const String zipCode = "ZipCode";
  static const String others = "Others";
  static const commonEntries = "Most Common Entries";
  static const acronymCertLicensing = [
    cDBC,
    cCRT,
    cPDT,
    cPDTKA,
    aaai,
    aaap,
    aanpcb,
    ab,
    abam,
    abfm,
    abim,
    abns,
    abos,
    abpmr,
    abpts,
    abs,
    ace,
    acsfC3,
    acsfC4,
    acsm,
    aCTION,
    aea,
    afaC3,
    afaC4,
    afaa,
    afpa,
    aifC3,
    aifC4,
    ancc,
    apte,
    arc,
    asca,
    asfa,
    ba,
    bodi,
    btfL1,
    btfL2,
    btfL3,
    cfL1,
    cfL2,
    cfL3,
    cfL4,
    cfp,
    cfsc,
    chfiC3,
    chfiC4,
    cimspa,
    cptn,
    cscca,
    cscs,
    csep,
    eif,
    ekfa,
    eqfL1,
    eqfL2,
    eqfL3,
    eqfL4,
    eqfL5,
    eqfL6,
    eqfL7,
    eqfL8,
    ereps,
    fm,
    fms,
    ggs,
    hfe,
    ifpa,
    isma,
    issa,
    iNELDA,
    lm,
    mda,
    mf,
    mnu,
    nasm,
    nata,
    nccp,
    nccpt,
    ncsf,
    neta,
    nfpt,
    npti,
    nsca,
    onfitC3,
    onfitC4,
    pces,
    pct,
    pn,
    ptaC3,
    ptaC4,
    refit,
    rn,
    rrca,
    ryt200,
    ryt300,
    ryt500,
    schwinn,
    scw,
    spra,
    ss,
    trx,
    uefaPro,
    uefaA,
    uefaB,
    uefaC,
    uefaEya,
    uefaFb,
    uefaGa,
    uefaGb,
    uefaYb,
    wowsaL1,
    wowsaL2,
    wowsaL3,
    wowsaL4,
    yogaFit,
    zumba,
  ];
  static const certLicensingBody=[
    certifiedDogBehaviorConsultant,
    certifiedCanineRehabilitationTherapist,
    certifiedProfessionalDogTrainerKS,
    certifiedProfessionalDogTrainer,
    americanAerobicAssociationInternational,
    americanAcademyOfAddictionPsychiatry,
    americanAssociationOfNursePractitionersCertificationBoard,
    aquaBarre,
    americanBoardOfAddictionMedicine,
    americanBoardOfFamilyMedicine,
    americanBoardOfInternalMedicine,
    americanBoardOfNeurologicalSurgeons,
    americanBoardOfOrthopaedicSurgery,
    americanBoardOfPhysicalMedicineAndRehabilitation,
    americanBoardOfPhysicalTherapySpecialties,
    americanBoardOfSurgery,
    americanCouncilOnExercise,
    australianCollegeOfSportAndFitnessCertificateIII,
    australianCollegeOfSportAndFitnessCertificateIV,
    americanCollegeOfSportsMedicine,
    aCTION,
    aquaticExerciseAssociation,
    australianFitnessAcademyCertificateIII,
    australianFitnessAcademyCertificateIV,
    athleticsAndFitnessAssociationOfAmerica,
    americanFitnessProfessionalsAndAssociates,
    australianInstituteOfFitnessCertificateIII,
    australianInstituteOfFitnessCertificateIV,
    americanNursesCredentialingCenter,
    academyOfAppliedPersonalTrainingEducation,
    americanRedCross,
    americanSwimmingCoachesAssociation,
    americanSportsAndFitnessAssociation,
    barreAbove,
    formerlyBeachbody,
    britishTriathlonFederationLevelOne,
    britishTriathlonFederationLevelTwo,
    britishTriathlonFederationLevelThree,
    crossFitLevelOne,
    crossFitLevelTwo,
    crossFitLevelThree,
    crossFitLevelFour,
    canfitproPersonalTrainingSpecialist,
    certifiedFunctionalStrengthCoach,
    cleanHealthFitnessInstituteCertificateIII,
    cleanHealthFitnessInstituteCertificateIV,
    charteredInstituteForTheManagementOfSportAndPhysicalActivity,
    certifiedProfessionalTrainersNetwork,
    collegiateStrengthAndConditioningCoachesAssociation,
    certifiedStrengthAndConditioningSpecialists,
    canadianSocietyOfExercisePhysiology,
    europeanInstituteOfFitness,
    energyKettlebellFitnessAcademy,
    europeanQualificationFrameworkLevelOne,
    europeanQualificationFrameworkLevelTwo,
    europeanQualificationFrameworkLevelThree,
    europeanQualificationFrameworkLevelFour,
    europeanQualificationFrameworkLevelFive,
    europeanQualificationFrameworkLevelSix,
    europeanQualificationFrameworkLevelSeven,
    europeanQualificationFrameworkLevelEight,
    europeanRegisterOfExerciseProfessionals,
    fitnessMentors,
    functionalMovementSystems,
    girlsGoneStrong,
    healthAndFitnessEducation,
    internationalFitnessProfessionalsAssociation,
    internationalSportsMedicineAssociation,
    internationalSportsSciencesAssociation,
    internationalEndOfLifeDoulaAssociation,
    lesMillsBodypump,
    madDoggAlthletics,
    mixxedfit,
    macNutritionUni,
    nationalAcademyOfSportsMedicine,
    nationalAthleticTrainersAssociation,
    nationalCoachingCertificationProgram,
    nationalCouncilForCertifiedPersonalTrainers,
    nationalCouncilOnStrengthAndFitness,
    nationalExerciseTrainersAssociation,
    nationalFederationOfPersonalTrainer,
    nationalPersonalTrainingInstitute,
    nationalStrengthAndConditioningAssociation,
    onfitTrainingCollegeCertificateIII,
    onfitTrainingCollegeCertificateIV,
    pregnancyAndPostpartumCorrectiveExerciseSpecialist,
    patientCareTechnician,
    precisionNutrition,
    personalTrainingAcademyGlobalCertificateIII,
    personalTrainingAcademyGlobalCertificateIV,
    refitRevolution,
    registeredNurse,
    roadRunnersClubOfAmerica,
    registeredYogaTraining200Hour,
    registeredYogaTraining300Hour,
    registeredYogaTraining500Hour,
    schwinnIndoorCycling,
    sarasCityWorkoutFitnessEducation,
    saskatchewanParksAndRecreationAssociation,
    silverSneakers,
    totalResistanceExercise,
    unionOfEuropeanFootballAssociationsProDiploma,
    unionOfEuropeanFootballAssociationsADiploma,
    unionOfEuropeanFootballAssociationsBDiploma,
    unionOfEuropeanFootballAssociationsCDiploma,
    unionOfEuropeanFootballAssociationsEliteYouthA,
    unionOfEuropeanFootballAssociationsFutsalB,
    unionOfEuropeanFootballAssociationsGoalkeeperA,
    unionOfEuropeanFootballAssociationsGoalkeeperB,
    unionOfEuropeanFootballAssociationsYouthB,
    worldOpenWaterSwimmingAssociationLevelOne,
    worldOpenWaterSwimmingAssociationLevelTwo,
    worldOpenWaterSwimmingAssociationLevelThree,
    worldOpenWaterSwimmingAssociationLevelFour,
    yogaFit,
    zumba,
  ];

  static const String advancedGIMIS = 'Advanced GI MIS';
  static const String animalTraining = 'Animal training';
  static const String backScratching = 'Back scratching';
  static const String boxing = 'Boxing';
  static const String calisthenics = 'Calisthenics';
  static const String childPsychology = 'Child psychology';
  static const String correctiveExercise = 'Corrective exercise';
  static const String cycling = 'Cycling';
  static const String dentalHygiene = 'Dental Hygiene';
  static const String diabetesPreventionAndCare = 'Diabetes prevention & care';
  static const String disability = 'Disability';
  static const String enduranceRunning = 'Endurance running';
  static const String generalExercise = 'General exercise';
  static const String geriatricNurse = 'Geriatric nurse';
  static const String glaucoma = 'Glaucoma';
  static const String groupFitness = 'Group fitness';
  static const String habitFormation = 'Habit formation';
  static const String healthEducation = 'Health education';
  static const String hockey = 'Hockey';
  static const String injuryPrevention = 'Injury prevention';
  static const String internalMedicine = 'Internal medicine';
  static const String menopause = 'Menopause';
  static const String muscleGain = 'Muscle gain';
  static const String neonatology = 'Neonatology';
  static const String nurse = 'Nurse';
  static const String nutrition = 'Nutrition';
  static const String obGyn = 'Ob-gyn';
  static const String olympicSpecific = 'Olympic-specific';
  static const String oncology = 'Oncology';
  static const String orthopaedics = 'Orthopaedics';
  static const String personalTraining = 'Personal training';
  static const String physiotherapy = 'Physiotherapy';
  static const String physiqueAndBodybuilding = 'Physique & Bodybuilding';
  static const String postureCorrection = 'Posture correction';
  static const String prePostnatal = 'Pre/Postnatal';
  static const String primaryCare = 'Primary care';
  static const String psychiatry = 'Psychiatry';
  static const String qiGong = 'Qi Gong';
  static const String rehabilitation = 'Rehabilitation';
  static const String resistanceTraining = 'Resistance training';
  static const String seniorPopulation = 'Senior population';
  static const String sportSpecific = 'Sport specific';
  static const String strengthAndConditioning = 'Stength & Conditioning';
  static const String swimming = 'Swimming';
  static const String taiChi = 'Tai Chi';
  static const String toning = 'Toning';
  static const String weightLifting = 'Weight lifting';
  static const String weightLossGain = 'Weight loss/gain';



  static const expertAreasOfSpecialty  = [
    advancedGIMIS,
    animalTraining,
    backScratching,
    bakeNCook,
    boxing,
    calisthenics,
    childPsychology,
    correctiveExercise,
    cycling,
    dance,
    dentalHygiene,
    diabetesPreventionAndCare,
    disability,
    enduranceRunning,
    generalExercise,
    geriatricNurse,
    glaucoma,
    groupFitness,
    habitFormation,
    healthEducation,
    hockey,
    injuryPrevention,
    internalMedicine,
    menopause,
    muscleGain,
    neonatology,
    nurse,
    nutrition,
    obGyn,
    olympicSpecific,
    oncology,
    orthopaedics,
    personalTraining,
    physiotherapy,
    physiqueAndBodybuilding,
    plyometrics,
    postureCorrection,
    prePostnatal,
    primaryCare,
    psychiatry,
    qiGong,
    rehabilitation,
    resistanceTraining,
    seniorPopulation,
    sportSpecific,
    strengthAndConditioning,
    swimming,
    taiChi,
    toning,
    triathlon,
    volleyball,
    weightLifting,
    weightLossGain,
  ];
  static const areasOfExpertise = [
    dance,
    olympicWeighlifting,
    volleyball,
    yoga,
    strengthConditioning
  ];
  static const asmr = "ASMR";
  static const physiology = "Physiology";
  static const doula = "Doula";
  static const familyMedicine = "Family Medicine";
  static const bakeNCook = "Bake n Cook";
  static const mentalHealth = "Mental Health";
  static const injuryRehab = "Injury Rehab";
  static const meditationMindfulness = "Meditation & Mindfulness";
  static const massageTherapy = "Massage Therapy";
  static const mealPrep = "Meal Prep";
  static const trainerAreasOfSpecialty = [
    asmr,
    physiology,
    doula,
    familyMedicine,
    bakeNCook,
    mentalHealth,
    injuryRehab,
    meditationMindfulness,
    massageTherapy,
    mealPrep
  ];
  static const certNsca = "NSCA";
  static const certYogafit = "YogaFit";
  static const certAce = "ACE";
  static const certAfaa = "AFAA";
  static const certNasm = "NASM";
  static const yourTitle = "Your Title";
  static const basedHint = "Based in...";
  static const city = "City";
  static const stateRegion = "State/Region";
  static const country = "Country";
  static const trainerSince = "Trainer Since";
  static const expertSince = "Expert Since";
  static const numberLocations = "Number of Locations";
  static const establishedOn = "Established On...";
  static const leadership = "Leadership";
  static const noneYet = "None Yet";
  static const certificationsSubtitle = "Certification/Licensure";
  static const degreesSubtitle = "Relevant Degrees";
  static const bachelorHint = "Bachelor's in..";
  static const masterHint = "Master's in..";
  static const phdHint = "PhD in..";
  static const bachelorsIn = "Bachelor's in";
  static const associateIn = "Associate in";
  static const mastersIn = "Master's in";
  static const doctorateIn = "Doctorate in";
  static const addLeader = "Add/Edit a Leader";

  static const save = "Save";
  static const delete = "Delete";
  static const remove = "Remove";
  static const saveDraft = "Save Draft";
  static const edit = "Edit";
  static const verify = "Verify";
  static const undo = "Undo";
  static const redo = "Redo";
  static const revert = "Revert";
  static const contact = "Contact";
  static const duplicate = "Duplicate";
  static const specialGuest = "Special Guest";
  static const agenda = "Agenda.";
  static const fave = "Fave";
  static const unFave = "Unfave";
  static const report = "Report";
  static const reported = "Reported";

  static const toastMessageOnBcastStudy = "Study bcasted to village";
  static const toastMessageOnBcastSesh = "Sesh bcasted to village";
  static const toastMessageOnBcastProgram = "Program bcasted to village";
  static const toastMessageOnBcastVideo = "Video bcasted to village";

  static const toastMessageOnAlreadyReported = "Already reported";
  static const toastMessageOnReportSesh = "Sesh reported";
  static const toastMessageOnReportVideo = "Video reported";
  static const toastMessageOnReportProgram = "Program reported";
  static const toastMessageOnReportStudy = "Study reported";
  static const toastMessageOnReportProfile = "Profile reported";
  static const toastMessageOnReportResponse = "Response reported";
  static const toastMessageOnReportPost = "Post reported";

  static const toastMessageOnUnFaved = "Unfaved";
  static const toastMessageOnFaveVideo = "Faved video added to upcoming";
  static const toastMessageOnFaveProgram = "Faved program added to upcoming";
  static const toastMessageOnFaveSesh = "Faved sesh added to upcoming";
  static const toastMessageOnFaveStudy = "Faved study added to upcoming";

  static const monday = 'Monday';
  static const tuesday = 'Tuesday';
  static const wednesday = 'Wednesday';
  static const thursday = 'Thursday';
  static const friday = 'Friday';
  static const saturday = 'Saturday';
  static const sunday = 'Sunday';
  static const daysOfTheWeek = [
    monday,
    tuesday,
    wednesday,
    thursday,
    friday,
    saturday,
    sunday
  ];
  static const mondayShort = 'Mon';
  static const tuesdayShort = 'Tue';
  static const wednesdayShort = 'Wed';
  static const thursdayShort = 'Thur';
  static const fridayShort = 'Fri';
  static const saturdayShort = 'Sat';
  static const sundayShort = 'Sun';
  static const mondayLetter = 'M';
  static const tuesdayLetter = 'Tu';
  static const tuesdaySingleLetter = 'T';
  static const wednesdayLetter = 'W';
  static const thursdayLetter = 'Th';
  static const fridayLetter = 'F';
  static const saturdayLetter = 'Sa';
  static const saturdaySingleLetter = 'S';
  static const sundayLetter = 'Su';
  static const daysOfTheWeekShort = [
    mondayShort,
    tuesdayShort,
    wednesdayShort,
    thursdayShort,
    fridayShort,
    saturdayShort,
    sundayShort
  ];
  static const daysOfTheWeekLetter = [
    mondayLetter,
    tuesdayLetter,
    wednesdayLetter,
    thursdayLetter,
    fridayLetter,
    saturdayLetter,
    sundayLetter
  ];
  static const daysOfTheWeekSingleLetter = [
    mondayLetter,
    tuesdaySingleLetter,
    wednesdayLetter,
    tuesdaySingleLetter,
    fridayLetter,
    saturdaySingleLetter,
    saturdaySingleLetter
  ];

  static const fitnessExpert = "Fitness";
  static const sportsPerformanceExpert = "Sports";
  static const medicalExpert = "Medical";
  static const nutritionExpert = "Nutritional";
  static const generalHealthExpert = "General Health";
  static const expertTypes = [
    fitnessExpert,
    sportsPerformanceExpert,
    medicalExpert,
    nutritionExpert,
    generalHealthExpert
  ];

  static const companyBusiness = "Company";
  static const institutionBusiness = "Institution";
  static const organizationBusiness = "Organization";
  static const businessTypes = [
    companyBusiness,
    institutionBusiness,
    organizationBusiness
  ];

  static const athleticTrainer = "Athletic";
  static const trainerTypes = [athleticTrainer, fitnessExpert];

  static const president = "President";
  static const ceo = "CEO";
  static const director = "Director";
  static const manager = "Manager";
  static const coordinator = "Coordinator";
  static const gradAssistant = "Grad. Assistant";
  static const intern = "Intern";
  static const leaderTypes = [
    president,
    ceo,
    director,
    manager,
    coordinator,
    gradAssistant,
    intern
  ];

  static const drTitle = "Doctor ";
  static const coachTitle = "Coach";
  static const senseiTitle = "Sensei";
  static const noneTitle = "None";
  static const chefTitle = "Chef";
  static const professorTitle = "Professor";

  static const drTitleAbbreviated  = "Doc.";
  static const coachTitleAbbreviated = "Coh.";
  static const senseiTitleAbbreviated = "Sei.";
  static const noneTitleAbbreviated = "None";
  static const chefAbbreviated = "Cf.";
  static const professorAbbreviated = "Prof.";
  static const  preferredPayout = "Preferred Payout";
  static const preferredPaymentAndPayout = "Preferred Payment and Payout";
  static const paymentCardOptions = [none,preferredPayment,preferredPayout,preferredPaymentAndPayout];
  static const titles = [noneTitle, drTitle, coachTitle, senseiTitle,chefTitle,professorTitle];

  static const selectDate = "Select Date";
  static const selectTime = "Select Time";
  static const selectLocation = "Select Location";
  static const enterDuration = "Duration (mins)";
  static const span = "Span";
  static const intendedFor = "Intended For";
  static const For = "For";
  static const intensity = "Intensity";
  static const linkedStudyPosts = "Linked Study Posts";
  static const linkedVideos = "Linked Videos";
  static const schedule = "Schedule";
  static const startDate = "Start Date";
  static const endDate = "End Date";
  static const goalTitleHint = "Title";
  static const programTitleHint = "Program Title";
  static const every = "Every";
  static const weeks = "Week(s)";
  static const sets = "Sets";
  static const titleError = "Provide a title";
  static const passError = "4 characters minimum";
  static const passMaxError = "20 characters maximum";
  static const descriptionError = "Provide a description";
  static const noIntensityError = "Select at least one intensity";
  static const tiesTapMessage = "For programs tied to a business";
  static const saveProgramDraftMessage = "Draft saved in your dash";
  static const programCreateNoCapacityError = "Enter a capacity";
  static const programCreateCapacityLessThanTwoError = "Must be > 1 for Group";
  static const programCreateNoIsGroupSelectedError =
      "Select Personal or Group for the program";
  static const programCreateNoDescriptionError = "Enter a description";
  static const programCreateNoFocusError = "Enter a focus";
  static const programCreateNoWelcomeMessageError = "Enter a welcome message";
  static const programCreateNoPhoto = "Select a cover photo";
  static const programCreatePlusesFocusesFirstExperienceNotAllowed =
      "First experience is not allowed as a plus or focus. We will add the first experience when applicable.";
  static const noSexError = "Select at least one intended sex";
  static const noDaysError = "Select at least one day of the week";
  static const noOccurrencesError =
      "Set start and end times for at least one day of the week";
  static const startTimeError = "Please set start time before the end time";
  static const noStartDateError = "Select a start date";
  static const noFrequencyError = "Select a frequency";
  static const noStartTimeError = "Select a start time";
  static const noEndTimeError = "Select an end time";
  static const noEndDateError = "Select an end date";
  static const noRecurrenceStartDateError =
      "Select a start date for the recurring sesh";
  static const noRecurrenceEndDateError =
      "Select an end date for the recurring sesh";
  static const noRecurrenceStartTimeError =
      "Select a start time for the recurring sesh";
  static const noRecurrenceEndTimeError =
      "Select an end time for the recurring sesh";
  static const noRecurrenceDaysError =
      "Select at least one day for the recurring sesh";
  static const focusError = "Provide a focus for the sesh";
  static const accessError = "Set access";
  static const purposeError = "Provide a purpose for the event";
  static const welcomeMessageError = "Provide a welcome message";
  static const ticketPriceError = "Provide a ticket price for the event";
  static const goalAmountError = "Provide a goal amount for the fundraiser";
  static const startHasPassedError = "Start date has already passed";
  static const startBeforeGoalStartError =
      "Start date is before goal start date.";
  static const endIsImpossibleError = "End date can't be before start date";
  static const weeklyError = "Select a weekly frequency";
  static const setError = "Select a number of sets";
  static const errorOccurredPleaseRetry = "Error Occurred! Please Retry";
  static const unitError = "Select a unit";
  static const amountError = "Please select an amount";
  static const durationError = "Invalid duration";
  static const noLocationError = "Select a location";
  static const availableFrequenciesError =
      "Select one or more frequency options.";
  static const rateError = "Enter an hourly rate";
  static const availableDaysError = "Enter the available days";
  static const availablePeriodsError = "Enter the available periods";
  static const plusesError = "Enter the pluses for this program";
  static const ok = "Ok";
  static const pleaseSelectAnAs = "Select an AS";
  static const onRouteSesh = "Going to your sesh location";
  static const onRouteProgram = "Going to your program location";
  static const virtual = "Virtual";
  static const pasteLinkIfApplicable = "Paste  link (if applicable)";
  static const onlyVirtual = "Only Virtual";
  static const noTitle = "No Title";
  static const pleaseWait = "Please Wait";

  static const emailNotVerified = "Verify your email before continuing";
  static const phoneNotVerified = "Verify your phone before continuing";
  static const verificationCodeSentToEmail =
      "A verification code that expires in a few minutes has been sent to your email. Check your junk or spam folder if it's not in your inbox. Retrieve it and enter it in the blue Verify box. If entered correctly, you should see a green checkmark beside your email. You can resend the code by clicking the email box again and selecting okay on your keyboard or selecting another box";
  static const verificationCodeSentToPhone =
      "A verification code that expires in a few minutes has been sent to your phone. Retrieve it and enter it in the blue Verify box. If entered correctly, you should see a green checkmark beside your phone number. You can resend the code by clicking the phone box again and selecting okay on your keyboard or selecting another box";
  static const mVerify = "M- Verify";
  static const emailVerified = "Email address verified";
  static const phoneVerified = "Phone number verified";
  static const enterEmailForVerification =
      "Enter email address for verification";
  static const enterPhoneForVerification =
      "Enter phone number for verification";
  static const phoneNumberVerified = "Phone number verified";
  static const enterCodePrompt =
      "Please enter the code sent to your phone. It'll be used to verify your phone number and create your account ";
  static const enterCodeHint = "Enter code";
  static const somethingWentWrong = "Something went wrong. Try again later";
  static const genericSignupError =
      "There was an error signing up, please try again later";
  static const genericSigninError = "Sign in attempt was unsuccessful";

  static const passwordResetEmailSent =
      "Password reset instructions were sent to your email";
  static const unableToReset =
      "We were unable to send the instructions to your email, please try again";
  static const unableToSignIn =
      "We were unable to sign you in, please try again";
  static const noUserFound =
      "There is no user corresponding to that email address";

  static const signupGoalPrompt =
      "Your default goal begins tomorrow and runs till the end of the year (unless you modify it) giving you time to setup your account.";

  static const activityTitle = "Activity";
  static const timerTitle = "Timer";
  static const distanceTitle = "Distance";
  static const metric = "Metric";
  static const imperial = "Imperial";
  static const pipe = "|";

  static var todayTimeDifferential = "today";
  static var agoTimeDifferential = "ago";
  static var leftTimeDifferential = "left";
  static var inTimeDifferential = "in";
  static var secsTimeUnit = "secs";
  static var secTimeUnit = "sec";
  static var minsTimeUnit = "mins";
  static var minTimeUnit = "min";
  static var hrsTimeUnit = "hrs";
  static var hrTimeUnit = "hr";
  static var daysTimeUnit = "days";
  static var dayTimeUnit = "day";
  static var dyTimeUnit = "dy";
  static var weeksTimeUnit = "weeks";
  static var wkTimeUnit = "wk";
  static var monthsTimeUnit = "months";
  static var moTimeUnit = "mo";
  static var yearsTimeUnit = "years";
  static var yearsTimeUnitShort = "yrs";
  static var yrTimeUnit = "yr";

  static var addGoal = "New Goal";
  static var addGroup = "Add Group";
  static var editGoal = "Edit Goal";
  static var currentGoal = "Current Goal";
  static var add = "Add";
  static var added = "added";

  static var studyTitle = "Study Title";
  static var studyPost = "Study Post";
  static var studyPostSummary = "Post Summary";

  static const noStudyListTitleError = "Enter a title for the List tab";
  static const noStudyListContentError = "Enter content for the List tab";

  static const noStudyTableTitleError = "Enter a title for the Table tab";
  static const noStudyTableContentError = "Enter content for the Table tab";

  static const noStudyChecklistTitleError =
      "Enter a title for the Checklist tab";
  static const noStudyChecklistContentError =
      "Enter content for the Checklist tab";

  static const noStudyParagraphTitleError =
      "Enter a title for the Paragraph tab";
  static const noStudyParagraphContentError =
      "Enter content for the Paragraph tab";

  static const noStudyTitleError = "Enter a Title";
  static const noStudyCoverPhotoError = "Cover photo cannot be empty.";
  static const noStudyRecipeTitleError = "First tab title cannot be empty.";
  static const noStudyRecipeContentError = "First tab content cannot be empty.";
  static const noResponseTypeError = "Select a response type.";

  static const selectVideo = "Select Video";
  static const cancel = "Cancel";

  static const selectProgram = "Select Program";

  static const emptyEvaluationError = "Please enter an evaluation";
  static const emptyProgramError = "Please select a program";
  static const emptyRatingError = "Please select a rating";

  static const starVillagePost = "Star Post";
  static const unstarVillagePost = "Unstar Post";

  static const avatar = "Avatar";
  static const duration = "Duration";
  static const tags = "Tags";

  static const enterTags = "Comma Seperated";
  static const disableResponses = "Disable responses";
  static const enableResponses = "Enable responses";
  static const disabledResponses = "Disabled responses";
  static const enabledResponses = "Enabled responses";
  static const disabledBroadCast = "Disable bcast";
  static const enabledBroadCast = "Enabled bcast";

  static const before = "Before";
  static const after = "After";
  static const youAreAlreadyInProgram = "You are already in the program";
  static const atleastOneIsInYourProgram = 'At least one is in your program';
  static const currentlyInYourProgram = 'Currently in your program(s)';
  static const done = "Done";
  static const preview = "Preview";
  static const browseGallery = "Browse Gallery";
  static const useCamera = "Use a camera";
  static const or = "or";
  static const villagePostHint1 = "Remember you’re an influence";
  static const villagePostHint2 = "Inspire someone today";
  static const villagePostHint3 = "Be the kind of motivator you would want";
  static const villagePostHints = [
    villagePostHint1,
    villagePostHint2,
    villagePostHint3
  ];
  static const bnaShort = "BnA";
  static const goLive = "Go Live";
  static const bcast = "Bcast";
  static const addPost = "Add to your post before bcasting";
  static const bcasted = "Bcasted";
  static const addMembers = 'Add Member';
  static String villageSearchHint(String hint) => "Search for $hint";
  static const searchPChat = "Search your private chat";
  static const searchSavedMessages = 'Search your saved messages';
  static const searchVideo = "Search video";
  static const searchStudy = "Search study";
  static const gallery = "Gallery";
  static const camera = "Camera";
  static const pdf = "PDF";
  static const pdfDocument = "PDF Document";
  static const share = "Share";

  static const incorrectPinError = "Incorrect pin";
  static const doesNotMatchPinError =
      "That pin doesn't match your first entry. Please Try Again";
  static const pinLoginHey = "Hey";
  static const pinLoginSignUp = "Create a new pin";
  static const pinLoginReenter = "Re-enter the pin";
  static const enterYourPin = "Enter your pin";
  static const pinUpdateSuccess = "Pin updated successfully";
  static const one = "1";
  static const two = "2";
  static const three = "3";
  static const four = "4";
  static const five = "5";
  static const six = "6";
  static const seven = "7";
  static const eight = "8";
  static const nine = "9";
  static const zero = "0";
  static const decimal = ".";
  static const blank = "";

  static const access = "Access";
  static const public = "Public";
  static const private = "Private";
  static const regular = "Regular";
  static const event = "Event";
  static const fundraiser = "Fundraiser";
  static const seshType = "Sesh Type";
  static const purpose = "Purpose";
  static const enterPurpose = "Enter purpose";
  static const ticketPrice = "Ticket Price";
  static const welcomeMessage = "Welcome Message";
  static const enterWelcomeMessage = "Enter welcome message";
  static const goalAmount = "Goal Amount";
  static const suggestedDonations = "Suggested Donations";
  static const deets = "Deets";
  static const frequency = "Frequency";
  static const frequencies = "Frequencies";
  static const freq = "Freq";
  static const goal = "Goal";
  static const pluses = "Pluses";
  static const plusesHint =
      "These are perks offered to clients in \naddition to the service you offer.\nSeparate multiple with a comma.";
  static const capacity = "Capacity";
  static const closeWhenBegins = "Close when \nit begins";
  static const group = "Group";
  static const groupName = "Group Name";
  static const customGroupName = "Custom name (optional)";
  static const groupNameTooLong =
      "Group name can't be longer than 20 characters";
  static const description = "Description";
  static const descriptionHint = "More details about your program";
  static const disclaimerHint = "Leave empty if you do not have any";
  static const disclaimer = "Disclaimer";
  static const thisProgramHasADisclaimer = "This program has a disclaimer";
  static const hrsPerWeek = "Hrs/week";
  static const days = "Days";
  static const period = "Period";
  static const periods = "Periods";
  static const mornings = "Mornings";
  static const afternoons = "Afternoons";
  static const evenings = "Evenings";
  static const daily = "Daily";
  static const weekly = "Weekly";
  static const biweekly = "Bi-weekly";
  static const triweekly = "Tri-weekly";
  static const monthly = "Monthly";
  static const biMonthly = "Bi-monthly";
  static const triMonthly = "Tri-monthly";
  static const hexaMonthly = "Hexa-monthly";
  static const dodecaMonthly = "Dodeca-monthly";
  static const rate = "Rate";
  static const perHour = "per hour";
  static const perDay = "per day";
  static const hoursPerDay = "hours per day";
  static const perMonth = "per month";
  static const ties = "Ties";
  static const useCurrentLocation = "Use Current Location";
  static const currentLocation = "Current Location";
  static const current = "Current";
  static const startChat = "Start Private Message";
  static const contactYourbelievers = "Contact your believers";
  static const addYourbelievers = "Add your believers";
  static const nobelieversToContact = "You have no believers to contact";
  static const singlePost = "Single Post";

  static seshAgeRestricted(String minAge, String maxAge) =>
      "Sesh restricted to $minAge - $maxAge years old";
  static programAgeRestricted(String minAge, String maxAge) =>
      "Program restricted to $minAge - $maxAge years old";
  static const seshLadiesRestricted = "Restricted to ladies only";
  static const programLadiesRestricted = "Restricted to ladies only";
  static const programInviteOnly = "Program is invite only";
  static const seshFellasRestricted = "Restricted to fellas only";
  static const programFellasRestricted = "Restricted to fellas only";
  static const programCapacityFull = "Program is full";
  static const seshInviteOnly = "Sesh is invite only";
  static const seshAlreadyStarted = "Sesh already started";
  static const seshJoinWarningMessage =
      "For your safety, always meet others at a public location. Never join a sesh at night with villagers you do not know.";
  static const programJoinWarningMessage =
      "For your security, never give payment information or money to anyone in any form. Always review the specialist's dash and eval before joining their program";
  static const beVigilant = "Be Vigilant!";
  static const muraChatHint = "Potential Questions";
  static const muraChatMyAccountQuestion = "My Account";
  static const muraChatMyTrainerExpertQuestion = "My Trainer/Expert";
  static const muraChatTechnicalQuestion = "Technical";
  static const muraChatBusinessQuestion = "Business Inquiry";
  static const muraChatQuestions = [
    muraChatMyAccountQuestion,
    muraChatMyTrainerExpertQuestion,
    muraChatTechnicalQuestion,
    muraChatBusinessQuestion
  ];
  static const na = "N/A";
  static const establishedOnPopUpText =
      "If you are an Institution, this date is when the recreation center was established and not the University (if different).";
  static const type = "Type";
  static const oneCertPerBox =
      "Enter one certification acronym or short-form per text box.";
  static const seshOgaMessage =
      "As the creator of this Sesh you are the Oga (pron: /Aw-gah/). As such, ensure everyone's safety for the duration of your sesh while challenging them to meet their intended Action Step(s). You got this Oga!";
  static noMoreThanMaxValues(int maxValue, String fieldName) =>
      "No more than $maxValue values allowed for $fieldName.";
  static const highlights = "Highlights";
  static const firstExperience = "First Experience";
  static const firstExperienceFE = "First Experience (FE)";
  static const minGroupProgramRate = "Min cost of \$10/mo";
  static const minPersonalProgramRate = "Min cost of \$2.50/hr";
  static const programStartedAndLockedError =
      "The program has already started and is locked. You can contact the specialist by selecting the ellipsis to the right of the program.";
  static const modeOnlyVirtualErrorMessage = 'Only Virtual is already selected';
  static const create = "Create";
  static const addStudys = "Add Studys";
  static const addVideos = "Add Videos";
  static const dontForgetStudyVideo =
      "Don’t forget to select studys and/or videos associated with this program.";
  static const modePersonalGroupFirstClick =
      "Note: your program can either be personal (one on one) or group (more than one), and never both.";
  static const vaudeoCallWarningMessage =
      "Your calls will last for 15mins at a time. Only you, the specialist, can initiate a vaudeo with a single client.";
  static const vaudeo = "Vaudeo";
  static const connectVideoCall = "Connect Video call";
  static const connectAudioCall = "Connect Audio call";
  static const connecting = "Connecting...";
  static const audio = "audio";
  static const audioCall = "Audio Call";
  static const videoCall = "Video Call";
  static const call = "call";
  static const caller = "Caller";
  static const receiver = "Receiver";
  static const missed = "Missed";
  static const vaudeoLog = "Vaudeo Log";
  static const callEndedAfter15Mins = "Call ended after 15 mins";
  static const callDeclined = "Call declined";
  static const modeMustSelectPersonalGroup = "Select Personal or Group first";
  static const draftGoalTitle = "Edit title";
  static const programGoalError =
      "Please add a goal for the program with at least 1 action step.";
  static const actionStepNullStartDateError =
      "Please make sure all the action steps in the program goal have a start date.";
  static const goToLink = "Go to link";
  static const website = "Website";
  static const linkedIn = "LinkedIn";
  static const instagram = "Instagram";
  static const facebook = "Facebook";
  static const wikipedia = "Wikipedia";
  static const twitter = "X";
  static const tikTok = "TikTok";
  static const youTube = "YouTube";
  static const snapChat = "Snapchat";
  static const socialLinks = "External Links";
  static const websiteHint = "www.mura.fit";
  static const linkedInHint = "www.linkedin.com/";
  static const instagramHint = "www.instagram.com/";
  static const facebookHint = "www.facebook.com/";
  static const twitterHint = "www.twitter.com/";
  static const tikTokHint = "www.tiktok.com/";
  static const youtubeHint = "YouTube link";
  static const snapChatHint = "www.snapchat.com/";
  static const wikipediaHint = "www.wikipedia.com/";
  static const unAcceptableLink = "Unacceptable link";
  static const aToZ = "A-Z";
  static const zToA = "Z-A";
  static const editProfilePic = "Edit Profile Picture";
  static const noUpcomingSesh = "You have no upcoming Sesh.";
  static const noUpcomingProgram = "You have no upcoming Program.";
  static const joinOrCreateOne = "Join or create one.";
  static const noFaves = "No faves.";
  static const motivatorsExplanation =
      "There are two types of motivators - Chief (top 2) and Supporting (bottom 4). Your chiefs are the ones that get alerted when you miss consecutive AS days.";
  static const reorder = "Reorder";
  static const sesh = "Sesh";
  static const seshTitle = "Sesh Title";
  static const you = "You";
  static const oga = "Oga";
  static const leave = "Leave";
  static const continueSignup = "Continue signup";
  static const leavingSignUpMessage =
      "Leaving Múra before completing your signup process will also delete your progress. Are you sure?";
  static const end = "End";
  static const expel = "Expel";
  static const expelled = "Expelled";
  static const expelMemebers = "Expel clients";
  static const expelVillagers = "Expel villagers";
  static const searchMemebers = "Search clients";
  static const sure = "Sure?";
  static const expelledFromSeshProgram = "Expelled - cannot re-join";
  static const yes = "Yes";
  static const no = "No";
  static const sureDeleteSesh = "Are you sure you want to delete this Sesh?";
  static const sureLeaveSesh = "Are you sure you want to leave this Sesh?";
  static const addOneGoal = "Add at least one goal";
  static const inviteOneMotivator = "Invite at least one motivator";
  static const takeASelfie = "Take a selfie";
  static const takeFE = "Take FE";
  static const createYourPhilosophy = "Create your philosophy";
  static const uploadYourIntroVideo = "Upload your intro video";
  static const createAtLeastOneProgram = "Create at least one program";
  static const verifyYourIdentity = "Verify your identity";
  static const proofOfCertLicense = "Proof of Certification or Licensure";
  static const proofOfDegree = "Proof of degree";
  static const createPurse =
      "Create Purse (Preferred Payment Method and Preferred Payout Method)";
  static const shareYourLocation =
      "Share Your Location (while I'm using the app)";
  static const sureDeleteProgram =
      "Are you sure you want to delete this Program?";
  static const sureLeaveProgram =
      "Are you sure you want to leave this Program?";
  static const String motivatorRequestSend = "Motivator request sent";
  static const String believerRequestSend = "Believer request sent";
  static String awatingUsersPendingRequest(String name) => "Awaiting $name’s response to your request";
  static const seshCreateDialogOnLocationSelection =
      'If your Sesh will be public (as opposed to "invite only"), make sure you select a public meeting location to make everyone feel comfortable joining.';
  static const mediaDeleted = "Media Deleted";
  static const clear = "Clear";
  static const viewResponses = "View responses";
  static const closeComments = "Close comments";
  static const closeQuestions = "Close questions";
  static viewAllResponses(int numResponses) =>
      "View all $numResponses responses";
  static viewAllComments(int numResponses) => "View all $numResponses comments";
  static viewAllQuestions(int? numResponses) =>
      "View all ${numResponses ?? ""} questions";
  static const viewMoreQuestions = "View more questions";
  static const viewMoreResponses = "View more responses";
  static const viewMoreComments = "View more comments";
  static const closeResponses = "Close responses";
  static const editPost = "Edit Post";
  static const editReply = "Edit Reply";
  static const editResponse = "Edit Response";
  static const ellipseLess = "...less";
  static const ellipseMore = "...more";
  static const more = "more";
  static const retract = "Retract";
  static const retake = "Retake";
  static const extend = "Extend";
  static const sg = "SG";
  static const sgInvitePuContent =
      'Note: You can only have one special guest at a time in a program. SG\'s join your program for free.';
  static const healthCard = "Health Card";
  static const searchHealthOptionCards = 'Search health options';
  static const poll = "Poll";
  static const sponsor = "Sponsor";
  static const specialistDeets = "Specialist Deets";
  static const certificationLicensure = "Certification/Licensure";
  static const ladies = "Ladies";
  static const ladiesOnly = "Ladies only";
  static const fellas = "Fellas";
  static const fellasOnly = "Fellas only";
  static const privateMessage =
      "You are sending a private message to this specialist";
  static const removeFromProgram = "Remove from Program";
  static const addToProgram = "Add to Program";
  static const invite = "Invite";
  static const invitation = "Invitation";
  static const invitebelievers = "Invite believers";
  static const inviteSG = "Invite SG";
  static const addVillagers = "Add villagers";
  static const invited = "Invited";
  static const invitedSG = "Invited SG";
  static const alreadyInvited = "Already invited";
  static const alreadyVerified = "Already verified";
  static const goalNotSet = "Goal has not been set yet";
  static const villagePost = "Village Post";
  static const villagePostResponse = "Village Post Response";
  static const reporting = "Reporting";
  static const whatAreYouReporting = "Be specific, what are you reporting?";
  static const describeWhatYouAreReporting = "Describe what you are reporting";
  static const emptyReportTestError =
      "Please enter a description of what you are reporting.";
  static const reportMessagePrefix = "I would like to report a";
  static const reason = "Reason";
  static unreadmessages(int length) => '$length unread';
  static reportMessageTemplate(
          {required String reportType, required String content}) =>
      "${AppLanguage.reportMessagePrefix} ${reportType.toLowerCase()}.\n\n${AppLanguage.reason}: $content";
  static const goToReported = "Go to reported";
  static const drMustHavePhd =
      "You must enter a doctorate degree since you selected 'Dr.' in a previous question";
  static const minorMustBeIndividual =
      "Your account has been changed to an individual account since you are younger than 18. Have someone in your family who is 18+ create the family account and add you as a member.";

  static originalVideoStudyisPrivate(bool isVideo) {
    String phrase = "";
    if (isVideo) {
      phrase = AppLanguage.video.toLowerCase();
    } else {
      phrase = AppConstants.study.toLowerCase();
    }
    return "The original $phrase is now private.";
  }

  static const noPostYet = "No posts yet";
  static const haventWrittenFirstPost = "You haven’t written your first post";
  static const yourStarredPostsAppearHere = "Your starred posts appear here";
  static const believeOtherVillagersToSeeTheirPosts =
      "Believe in other villagers to see their posts";
  static originalBcastDeleted(BcastType type) {
    String phrase = "";
    switch (type) {
      case BcastType.post:
        phrase = AppLanguage.post.toLowerCase();
        break;
      case BcastType.sesh:
        phrase = AppLanguage.sesh.toLowerCase();
        break;
      case BcastType.program:
        phrase = AppLanguage.program.toLowerCase();
        break;
      case BcastType.video:
        phrase = AppLanguage.video.toLowerCase();
        break;
      case BcastType.study:
        phrase = AppLanguage.study.toLowerCase();
        break;
      default:
        phrase = AppLanguage.post.toLowerCase();
        break;
    }
    return "The original $phrase has been deleted.";
  }

  static const views = "Views";
  static const videoLength3MinWarning =
      "Videos cannot be more than 3-mins long when uploading to the village.";
  static const videoLength15MinWarning =
      "Videos cannot be more than 15-mins long.";
  static const photoAttached = "Photo attached";
  static const attachedPhoto = "Attached Photo";
  static const videoAttached = "Video attached";
  static const mediaAttached = "Media attached";
  static const bnaAttached = "BnA attached";
  static const date = "Date";
  static const dates = "Dates";
  static const leftArrow = "<";
  static const rightArrow = ">";
  static const afterDateisBeforeBeforeDateError =
      'The "After" date cannot be before the "Before" date.';
  static const firstActionStep = 'First Action Step';
  static const questions = 'Questions';
  static const comments = 'Comments';
  static const aggregate = 'Aggregate';
  static const programPollOptionsChoicesMessage =
      'You can tap the icon to the left to make it a square (clients will be able to pick more than one answer for that question) or circle (clients will only be able to pick just one answer for that question)';
  static const runTime = 'Run time';
  static const votes = 'votes';
  static const vote = 'vote';
  //static const viewAllQuestions = 'View all questions';
  static const viewAllResults = 'View all results';
  static const pollResults = 'Poll Results';
  static const pollQuestions = 'Poll Questions';
  static const bcastPollOnlyOneWarning =
      'You cannot bcast a poll when you are the only one in the program';
  static const introVideoLengthOrientWarning =
      "Your intro video cannot be longer than 1-min and must be landscape orientation.";
  static const since = "Since";
  static const noEvalsMessage = "You are yet to receive your first eval.";
  static const noHelpedTrainedMessage =
      "You are yet to serve your first client. Create a new program and start promoting your services in the village. Invite friends and family to join Múra.";
  static const philosophyHint =
      "Helping villagers reach their God-given potential by motivating them towards accomplishment";
  static const reorderPrograms = "Reorder Programs";
  static const reorderSeshes = "Reorder Seshes";
  static const bcastToPrograms = "Bcast to Programs";
  static const bcastToSeshes = "Bcast to Seshes";
  static const bcastedToVillage = "Bcasted to village";
  static const selectAll = "Select All";
  static const selectNone = "Select None";
  static const enterMessageToProgramParticipants =
      "Post a chat message to multiple programs";
  static const enterMessageToSeshParticipants =
      "Post a chat message to multiple seshes";
  static const messageBcasted = "Bcasted to selected programs";
  static const programNoLongerAvailable = "Program no longer available";
  static const programDuplicated = "Program duplicated";
  static const inviteSpecialGuest = "Invite special guest";
  static const specialGuestInvited = "Special guest invited";
  static const inviteToProgramAsSGMessage =
      "You've been invited to join this program as a special guest. Accept the invitation in your notifications to join this program for free.";
  static const canOnlyDeleteIfProgramEmpty =
      "Can only delete when there is no one in the program. Ask the client(s) to either leave or expel them.";
  static const programIsDraft = "Program is a draft.";
  static const alreadyHaveMaxMotivatorsWarning = "You already have 6 motivators";
  static const alreadyHaveMaxMotivatingWarning = "Already motivating 10";
  static const cannotUpdateASofFutureorPreviousWeek =
      "Cannot update AS of previous or future weeks";
  static const cannotUpdateASofFuturedays = "Cannot update AS of a future day";
  static const doubleTapFutureStepWarning =
      "You cannot double tap to complete an AS of a future date. You can for a missed or current date";
  static const doubleTapOldStepWarning = "Cannot update AS of previous week.";
  static const action = "Action";
  static const noGoalsOrASWarning =
      "You must have at least one goal and one AS.";
  static const createGoal = "Create Goal";
  static const deleteGoalWarning =
      "Deleting your goal also deletes the AS. Are you sure you want to delete?";
  static const goalRepeatMessage = "Goal repeated. starts tomorrow.";
  static const deleteActionStepWarning =
      "Are you sure you want to delete this AS?";
  static const progSpecDubTapASInTrackWarning =
      "As the program specialist you cannot complete an AS in your program since it isn’t included on your profile as one of your 5 goals. Your clients however will be able to take this action.";
  static const villagerIsPrivateWarning = "Villager wants privacy";
  static String goalCompletionMessage(String goalTitle) =>
      "Congratulations on completing your $goalTitle goal.";
  static String padNoteTitle(int padLength) => "Note title $padLength";
  static const repeat = "Repeat";
  static const removeMotivatorMessage =
      "Are you sure you want to remove this motivator?";
  static const removeMotivating =
      "Motivating removed";
  static const removeBeliever =
      "Believer removed";
  static const removingbelieverConfirm =
      "Are you sure you want to stop this villager from believing you?";
  static const removingMotivatingConfirm =
      "Are you sure you want to stop motivating this villager?";
  static const uploadVideoFirstTimeInProfileMessage =
      'After you have uploaded your video, include a thumbnail and create or select a folder to keep it organized. Under "Viewable by" you can either make it private, public (free) or add the video to one or more programs (paid).';
  static const uploadStudyFirstTimeInProfileMessage =
      'After you have created your study create or select a folder to keep it organized. Under "Viewable by" you can either make it private, public (free) or add the study to one or more programs (paid).';
  static const uploadVideo = 'Upload Video';
  static const editVideo = 'Edit Video';
  static const attachVideo = 'Attach Video';
  static const selectFolder = 'Select Folder';
  static const newFolder = 'New Folder';
  static const viewableBy = 'Viewable by';
  static const readableBy = 'Readable by';
  static const youHaveNoPrograms = 'You currently have no active programs.';
  static const mustAttachVideoError = 'Please attach a video.';
  static const viewableByError = 'Make a selection in "Viewable by".';
  static const readableByError = 'Make a selection in "Readable by".';
  static const foldersError = 'Please select one or more folders.';
  static const recentlyViewed = 'Recently Viewed';
  static const recentlyRead = 'Recently Read';
  static const unassigned = 'Unassigned';
  static const editFolders = 'Edit folders';
  static const saveEdit = 'Save edit';
  static const deletetTabConfirmation =
      'Deleting this tab deletes everything in it. Are you sure?';
  static const String noteDeleted = "Note deleted";
  static deletedObjectMessage(String object) => "This $object is now deleted.";
  static privateObjectMessage(String object) => "This $object is now private.";
  static const deleteFolderConfirmation =
      'Are you sure you want to delete this folder? This does not delete the content in the folder.';
  static unassignedFolderSelectionMessage(String videoStudy) =>
      "$videoStudy's not in a program";
  static const uploaded = 'Uploaded';
  static deleteVideoStudyWithEllipsesWarning(String videoStudy) =>
      'Deleting this $videoStudy also removes it from any programs it is in. Are you sure?';
  static deleteVideoStudyFromProgramWithEllipsesWarning(String videoStudy) =>
      "Deleting this $videoStudy deletes it from its main source as well. Are you sure you don't just want to remove it from this program?";
  static const addedToProgram = 'Added to selected program.';
  static const removedFromProgram = 'Removed from program.';
  static String expelledMessage(String firstName, {required bool isSesh}) =>
      "$firstName was expelled from the ${isSesh ? AppLanguage.sesh : AppLanguage.program}";
  static const pleaseSelectOneOrMorePrograms =
      'Please select one or more programs.';
  static pleaseSelectOneOrMoreVideoStudys(String videoStudy) =>
      'Please select one or more ${videoStudy}s.';
  static mustJoinProgramToViewVideo(String videoStudy) =>
      "You have to join at least one of these programs (and complete or skip FE) to see this $videoStudy";
  static const linkedProgram = "Linked program";
  static const recipe = "Recipe";
  static const ingredients = "Ingredients";
  static const paragraph = "Paragraph";
  static const list = "List";
  static const table = "Table";
  static const checklist = "Checklist";
  static const publish = "Publish";
  static const recommendOtherStudys = "Recommend other studys";
  static const describeStudyInOnetoTwoWords =
      "Describe this study in 1 or 2 words.";
  static const folderNameAlreadyExists = "Folder name already exists";
  static const editPhrase = "Edit Phrase";
  static const recommend = "Recommend";
  static const recommended = "Recommended";
  static const responseType = "Response Type";
  static const responseTypeMessageBelow =
      "In both cases any villager will be able to reply to the response(s)";
  static const open = "Open";
  static const proResponse = "Pro Response";
  static const response = "Response";
  static const responses = "Responses";
  static const replies = "Replies";
  static const openResponseTypeDescription =
      "Any villager or client can respond to the study.";
  static const proResponseTypeDescription =
      "Only those with a BET star and at least a Master’s degree. Typically used for academic or research studys.";
  static const cited = "Cited";
  static const reference = "Reference";
  static const references = "References";
  static const replyToResponseHint = "Reply to this response";
  static const replyToCommentHint = "Reply to this comment";
  static const replyToQuestionHint = "Reply to this question";
  static const allResponses = "All Responses";
  static const allComments = "All Comments";
  static const allQuestions = "All Questions";
  static const searchStudys = "Search Studys";
  static const published = "published";
  static noStudysPublishedFavedMessage({bool faved = false}) =>
      "You have not ${faved ? AppLanguage.faved.toLowerCase() : AppLanguage.published} any studys to reference";
  static const textCited = "Text Cited";
  static const draftSavedPrivate = "Draft saved under Private";
  static const studyEditViewBackArrowWarning =
      "Are you sure you want to leave the editor without saving your progress?";
  static const yesLeave = "Yes, leave";
  static const update = "Update";
  static const updatePost = "Update your post";
  static const updateResponse = "Update your response";
  static const updateReply = "Update your reply";
  static const programGoal = "Program Goal";
  static const clientsGoal = "Client's Goal";
  static const easy = "Easy";
  static const medium = "Medium";
  static const intense = "Intense";
  static String intensityGaugeSelected(Intensity intensity) {
    String intensityString = "";
    switch (intensity) {
      case Intensity.easy:
        intensityString = AppLanguage.easy;
        break;
      case Intensity.medium:
        intensityString = AppLanguage.medium;
        break;
      case Intensity.intense:
        intensityString = AppLanguage.intense;
        break;
    }
    return "$intensityString gauge selected.";
  }

  static const actionStepNoIntensityError =
      "You must select one or more intensity gauges to indicate the difficulty level of your AS.";
  static const editingActiveActionStepWarning =
      "You are making changes to an active action step. This change will impact previous calendar days. This means:\n\n1. If the AS was completed on a Tues the 17th (for example), but then that day was changed to Wed the 18th (and it was not previously scheduled on Wednesdays), the AS and calendar day will now show as incomplete for Wed the 18th.\n\n2. Any other changes to the amount, unit, action, or sets of the action step will also be changed for all days in the calendar (including previous days).";
  static const warning = "Warning";
  static const capacityDisabledWarning =
      "Capacity must always be 1 for personal programs.";
  static const closeWhenItBeginsDisabledWarning =
      "This option is not relevant for personal programs, as there can only be 1 client.";
  static const newProgram = "New Program";
  static const groupProgram = "Group Program";
  static const personalProgram = "Personal Program";
  static const welcomeMessageHint =
      "What clients see when they enter this program.";
  static const programFreqChangedWarning =
      "You have made changes to your program frequency. As such, each AS frequency has been adjusted accordingly. We strongly recommend reviewing each goal AS and adjusting its frequency as needed.";
  static const programPostCreationPopUpMessage =
      "Your program has been published. You will receive a notification when a client joins this program. To increase the likelihood of more clients over time, bcast your program to the village and continue to build your believers. Remember, villagers talk; and when you focus on providing good services - with integrity and professionalism - they will invariably talk about it.";
  static const personalProgramCannotSkipFEMessage =
      "You cannot skip first experience for personal (that is, one-on-one) programs. Once you discuss your goal with the specialist in this program, you will be given the option to approve or decline the plan sent to you. Approving this plan - which will include the monthly rate typically within the price range - is completing FE in personal programs.";
  static const groupProgramSkipFEMessage =
      "Do you want to skip First Experience for this Program";
  static const whatIsFE = "What is first experience (FE)?";
  static const personalProgramFEExplanation =
      'Every villager on Múra gets to experience any program once before committing to it monthly. This is what we call FE. This allows you to determine whether a program or the specialist is the right fit for you. In personal programs like this one, you cannot skip FE, and to complete it you’ll have to approve the plan the specialist designs for your desired goal. In group programs, you have 30min after your first scheduled class ends to decide whether to remain or leave the program. If you remain you\'ll be charged for that month and every successive months until you select the leave button or until the program ends. If you leave before your first class + 30min, you won\'t be charged for the month. The benefit of skipping FE is to unlock resources like studys and/or videos linked to the program otherwise you’ll have to wait till your FE is used up to get access. In both cases, before entry you’ll know if you still have FE by selecting the desired program and looking for a distinctive First Experience tag under highlights in the drop-down - always the first one.';
  static const groupProgramFEExplanation =
      'Every villager on Múra gets to experience any program once before committing to it monthly. This is what we call FE. This allows you to determine whether a program or the specialist is the right fit for you. In group programs like this one, you have 30min after your first scheduled class ends to decide whether to remain or leave the program. If you remain you\'ll be charged for that month and every successive months until you select the leave button or until the program ends. If you leave before your first class + 30min, you won\'t be charged for the month. The benefit of skipping FE is to unlock resources like studys and/or videos linked to the program otherwise you’ll have to wait till your FE is used up to get access. In personal programs, you cannot skip FE, and to complete it you’ll have to approve the plan the specialist designs for your desired goal. In both cases, before entry you’ll know if you still have FE by selecting the desired program and looking for a distinctive First Experience tag under highlights in the drop-down - always the first one.';
  static const generalProgramFEExplanation =
      'Every villager on Múra gets to experience any program once before committing to it monthly. This is what we call FE. This allows you to determine whether a program or the specialist is the right fit for you. In group programs, you have 30min after your first scheduled class ends to decide whether to remain or leave the program. If you remain you\'ll be charged for that month and every successive months until you select the leave button or until the program ends. If you leave before your first class + 30min, you won\'t be charged for the month. The benefit of skipping FE is to unlock resources like studys and/or videos linked to the program otherwise you’ll have to wait till your FE is used up to get access. In personal programs, you cannot skip FE, and to complete it you’ll have to approve the plan the specialist designs for your desired goal. In both cases, before entry you’ll know if you still have FE by selecting the desired program and looking for a distinctive First Experience tag under highlights in the drop-down - always the first one.';
  static const invalidSecondHeightValueError =
      "Please enter a valid height value.";
  static const healthCardQuestionHeardCondition =
      "Has your doctor ever said that you have a heart condition and that you should only do physical activity recommended by a doctor?";
  static const healthCardQuestionChestPainDuringActivity =
      "Do you feel pain in your chest when you do physical activity?";
  static const healthCardQuestionChestPainAtRest =
      "In the past month, have you had chest pain when you were not doing physical activity?";
  static const healthCardQuestionDizzyLossOfConscious =
      "Do you lose your balance because of dizziness or do you ever lose consciousness?";
  static const healthCardQuestionBoneOrJoinProblem =
      "Do you have a bone or joint problem that could be made worse by a change in your physical activity?";
  static const healthCardQuestionDrugsForBPOrHeartCondition =
      "Is your doctor currently prescribing drugs (for example, water pills) for your blood pressure or heart condition?";
  static const healthCardAdditionalComments =
      "Anything else your specialist needs to know?";
  static const selectEmergencyContact = "Select Emergency Contact";
  static const askYourClient = "Ask your client to update this";
  static const healthCardDisclaimer =
      "Your health card is always visible to your specialist(s) in the program so ensure accuracy and depth in your responses.";
  static const WAICTermsAccepted = "I have reviewed and accept the WAIC terms.";
  static const WAICTermsShort = 'WAIC terms';
  static const conversionRateHeader = "Conversion rate";
  static const conversionRateAccepted = "Conversion rate terms";
  static conversionRateTerms ({ required String location, required String currencyName }) => 'I understand this program is based in $location ($currencyName), and the conversion rate may vary from month to month thereby changing how much I pay monthly. I accept that these changes due to the conversion rate will be made without prior notice. A 10% charge may be built into the price due to the sometimes fluctuating rates, and Múra may earn revenue from this conversion.';
  static const WAICTerms =
      "I understand that participating in any program, especially physical activities, has inherent dangers, and may cause serious injury, damage to my person and/or property, and/or possible death. I fully assume all of the risks associated with participating in this program.\n\nCertain factors may increase the risk of injury. These risk factors include, but not limited to, any form of tobacco, alcohol, or drug lifestyle, along with having a family history of any cardiovascular disease. We strongly recommend that villagers who have more than one of these risk factors seek the advice of a physician beforehand. To further reduce the risk of injury; all villagers are encouraged to begin new programs at low intensity and gradually increase the intensity over time if necessary.\n\nSome practices may not be safe under certain medical conditions. If I experience any physical or emotional pain or discomfort, I agree to listen to my body, adjust the practice, and ask for support from a medical provider.\n\nBy accepting, I hereby:\n\t1. Waive any and all claims or causes of action against and release from liability Múra, for any liability for injury, property damage, property loss, property theft, or death due to my participation in this program, the use of the program's equipment, and services.\n\t2. Agree to indemnify and hold harmless Múra for any claims, causes of action, or liability to any other person arising from my voluntary participation in the selected program(s) and\n\t3. Consent to receive any medical treatment deemed advisable during my participation in the program.\n\nI have read and fully understand this WAIC terms. I understand that the WAIC is only a section of Múra’s policies outlined in its entirety at www.mura.fit/policies. I understand that I have given up substantial rights by accepting it, and have accepted it voluntarily without any inducement, assurance, or guarantee being made to me. As such, by accepting I give a complete and unconditional release of all liability that have now or hereafter may have against Múra to the greatest extent allowed by law.\n\nFurthermore, I have reviewed the specialist’s profile, their rating, experience, philosophy and evals to aid in my decision to join this program. I understand that these are not Múra specialists, but rather, independent and/or business-associated specialists on Múra. As such, I understand that this specialist may have their own disclaimers, waivers and policies that may need to be accepted, signed and/or believed.";
  static const WAICTermsHeader =
      "Waiver of liability, Assumption of risk, Indemnity agreement and Consent to medical treatment (WAIC)";
  static const discloseToSpcialistInThisProgram = "Disclose to specialist in this program";
  static const healthCardNoteDoubleTapAction = "Deep blue ";
  static const healthCardNoteDoubleTapDescription = "disclose in all programs (double tap) • ";
  static const healthCardNoteSingleTapAction = "Sky blue ";
  static const healthCardNoteSingleTapDescription = "disclose in current program (single tap) • ";
  static const healthCardNoteNoFill = "No fill ";
  static const healthCardNoteNoFillDescription = "don't disclose • Tap pencil to view ";
  static const basics = "Basics";
  static const careETs= "CareETs";
  static const parQ= "PAR-Q";
  static const immunization = "Immunization";
  static const history = "History";
  static const allergies = "Allergies";
  static const tests= "Tests";
  static const language = "Language";
  static const hobby = "Hobby";
  static const bodyMeasurement = "Body Measurement";
  static const iAccept = "I accept";
  static const joinProgram = "Join Program";
  static const userLocation = 'userLocation';
  static const programAuthorLocation = 'programAuthorLocation';
  static const fetchMaxGoals = 'fetchMaxGoals';
  static const healthCardWeightWarning = "Please enter a weight.";
  static const healthCardHeightWarning =
      "Please enter a valid height. Since 12in equals 1ft, the inches box cannot exceed 12in. So 5ft 13in for instance, should actually be 6ft 1in.";
  static const healthCardWAICWarning = "Must accept WAIC terms";
  static const healthCardConversionRateWarning = "Must accept conversion rate terms";
  static const healthCardEmergencyContactWarning = "Select emergency contact";
  static const personalProgramNewClientPopUpHeader =
      "You have a potential client";
  static const personalProgramNewClientBubble1Text =
      "Introduce yourself and work with the client to figure out a plan including a schedule based on their availability and AS based on their goal. Remember you can also initiate a call with the client during this process.";
  static const personalProgramNewClientBubble2Text =
      "Once you have solidified a plan, swipe your chat screen right to update the agenda with the start date, frequency and goal/AS info.";
  static const personalProgramNewClientInfoNeededButtonText =
      "Info needed from client";
  static const updateAgenda = "Update agenda";
  static const programHrsPerDayWarning =
      "The hours per day cannot exceed ${AppConstants.maxProgramHrsPerDay}.";
  static const rateHintPerson = "2.50";
  static const rateHintGroup = "10.00";
  static const today = "Today";
  static const sendToClient = "Send to client";
  static const dismiss = "Dismiss";
  static const logsInfoMessage = "Logs older than 365 days are deleted";
  static const noCallLogs = "No call logs available.";
  static const agendaGoalNotReadyMessage =
      "Once the fields above have been completed, you will be able to set the goal and action steps.";
  static const uploadVideoTip =
      "Tip: changing your video view from 'Public/Private' to 'Unlisted' on Youtube removes it from public view there, while making it only visible here on Múra";
  static const programHrsPerDayEmpty =
      "The hours per day cannot be 0. Please add some times in the days section.";
  static const programFrequencyEmpty =
      "Please select a frequency for the program.";
  static const planSentToClient = "Plan sent to client";
  static const unableToSendPlan =
      "We were unable to send your plan at this time. Please double check your internet connection and try again.";
  static const endTimeBeforeStartTimeError =
      "End time cannot be before start time.";
  static const endTimeWithNoStartTime = "Please enter a start time.";
  static String hourlyRateChange(
          double? initialRate, double? finalRate, String currencySymbol) =>
      "Hourly rate changed from $currencySymbol$initialRate to $currencySymbol$finalRate";
  static const pendingClientApproval = "Plan is pending client's approval";
  static const confirm = "Confirm";
  static const tooManyGoalsToAcceptAgendaWarning =
      "You cannot approve this plan yet because you already have 5 goals on your profile, the maximum. You'll have to delete or complete at least one goal on your profile to join any program again.";
  static const tooManyGoalsToEnterProgram =
      "You already have ${AppConstants.maxGoals} goals";
  static const planApprovedToastMessage = "Plan approved. Goal added";
  static const planDeclinedToastMessage = "Plan declined.";
  static const personalProgPlanApprovedInfoMessage =
      "Plan approved. Prepare for first class.";
  static const personalProgPlanDeclinedInfoMessage =
      "Plan declined. Discuss with client.";
  static const agendaEditWarningIfPlanSentToClient =
      "Client must approve or decline your plan via notification bell before you can proceed. You can check in with the client or create another program if you have other potential clients.";
  static const planDeclineConfirmationMessage =
      "We are sorry this plan does not fit your needs. Discuss them again with the specialist in the program. Are you sure you want to decline?";
  static const confirmAcceptPlan =
      "Accepting this plan means you have completed first experience for this personal program and will start paying the monthly rate immediately until you leave the program. Have you reviewed the plan?";
  static const yesDecline = "Yes, decline";
  static String expelConfirmationMessage({required bool isSesh}) =>
      "Are you sure you want to expel the client? They will not be able to re-enter the ${isSesh ? AppLanguage.sesh : AppLanguage.program}.";
  static const yesExpel = "Yes, expel";
  static const notEditableProgramIsActiveWarning =
      "Not editable while program is active";
  static const notEditableSeshIsActiveWarning = "Not editable. Sesh is active";
  static const seshInvitedUser = "User has been invited";
  static const inviteUsers = 'Invite Users';
  static const fieldUpdatedMessage = "Field successfully updated";
  static const timeDifferenceIsNeg =
      "End time should be greater than start time";
  static const timeDifferenceRecIsNeg =
      "Recurring end time should be greater than start time";
  static fieldHasBeenUpdated(String field) => "$field has been updated";
  static const String awaitingSpecialistUpdate = "Awaiting specialist update";
  static const String addClientsGoalAfterDiscussion =
      "Add client’s goal after discussion";
  static const String programFull = "Program full";
  static const String programAlreadyStarted = "Program already started";
  static const String checklistIncomplete =
      "Must complete checklist on profile to access";
  static const String selectAGroupToDelete = "Select a group to delete";
  static const String firstSelectEdit = "First select \"Edit\"";
  static const String tapToJoin = "Tap to join";
  static const String youHaveBeenInvitedTo = "You have been invited to ";
  static String spotsLeft(int num) => "$num spot${num > 1 ? "s" : ""} left";
  static const String inviteSGPuHint =
      "Note: You can only have one special guest at a time in a program. SG's join your program for free.";
  static const toMotivate = "to motivate";
  static const businessEmail = "Business Email";
  static const businessAccess = "Business access";
  static const tryAgain = "Wrong. Try again";
  static const tryAgainButton = "Try again";
  static const acceptPolicies = "By logging in you accept our ";
  static const signInAcceptPolicies = "By logging in you accept our ";
  static const signUpAcceptPolicies = "By creating an account you accept our ";
  static const minorRestriction = "Minor restriction - invite only";
  static const newStudy = "New Study";
  static const videoTitle = "Video Title";
  static const videoLink = "Video Link";
  static const currentStudy = "Current Study";
  static const unfiltered = "Unfiltered - back to default view";
  static const String newInvite = "New invite";
  static const String confirmYourNewMotivator = "Confirm your new motivator";
  static const String confirmYourNewbeliever = "Confirm your new believer";
  static const String whoAreYouToThisPerson = "Who are you to this person?";
  static const String hisHer = "His/Her";
  static const String his = "His";
  static const String her = "Her";
  static const String thePerson = "The Person";
  static const String relationship = "Relationship";
  static const String skipFE = "Skip FE";
  static const String firstExperienceEnded = "First Experience ended";
  static const String autoUpdatesBasedOnTimeInDays =
      "Calculated based on times under “Days”";
  static const String pleaseEnterARelationship = "Enter a relationship";
  static const String pleaseEnterFirstName = "Enter first name";
  static const String pleaseEnterValidPhoneNumber =
      "Enter a valid phone number";
  static const String enterValidEmail = "Enter a valid email address";
  static const String enterValidNote = "Enter a note";
  static const String firstWeekOfMonth = "1st full wk";
  static const String secondWeekOfMonth = "2nd wk";
  static const String thirdWeekOfMonth = "3rd wk";
  static const String lastWeekOfMonth = "last full wk";
  static const String phoneNumberAlreadyInvited =
      "Phone number was already invited";
  static const String mustCompleteFEToView = "Must complete FE to view";
  static const String accepted = "Accepted";
  static const String confirmed = "Confirmed";
  static const String declined = "Declined";
  static const String turnOnLocationSesh =
      " location on your device to see seshes near you";
  static const String turnOnLocationProgram =
      " location on your device to see programs near you";
  static const String turnOn = "Turn On";
  static const String turnOnLocationTrack =
      "You have to turn on your location to track your workout";
  static const String turnOnLocationAddressFinder =
      "You have to turn on your location to locate an address";
  static const String downloadingNearby = "Downloading nearby";
  static const String gettingDeviceLocation = "Getting device location";
  static const String programDeleted = "Program deleted";
  static const String seshDeleted = "Sesh deleted";
  static const String userPresent = "Present - within 10m";
  static const String emergencyContact = "Emergency Contact";
  static const String emergency = "Emergency";
  static const String reviewPlan = "Review plan";
  static const String yesAccept = "Yes, accept ";
  static const String mustUpdatePlanInAgenda =
      "Must update plan in agenda";
  static const String clientMustFirstRespondToPlan =
      "Client must first respond to plan";
  static const String trackPUMessageUntilPlanAccept =
      "You’ll have to accept the plan your specialist sends to you in your notification bell before you can view this screen. Ask your specialist if you’re having any trouble.";
  static const String addingYouToProgram = "Adding you to program";
  static const String fewMoreThings = "Few more things..";
  static const String alertingTheSpecialist = "Alerting the specialist";
  static const String userInfoError = "Error with user data";
  static const enterAComma = "Enter a comma - 13 characters max";

  // Info Series Pop-Up Dialogs
  static const welcomePUMessage =
      "Here we support each other.\nHere we challenge each other.\nGet ready to motivate!";
  static const profileZero =
      "We call our users villagers of which you are now one. Let us now show you all of what Múra has to offer. Slide this pop-up to the left to get the tour started";
  static const profileOne =
      "You can edit and create up to 8 goals at a time and 30 action steps (AS) per goal. Add a goal by using the menu beside the Goal header.";
  static const profileTwo =
      "Under Upcoming you'll find the Seshes and Programs you've joined. Also, anything you fave can be found here.";
  static const profileThree =
      "You can have up to 6 motivators, and you can motivate up to 10. You can request a motivator by going to the villager’s profile and selecting their motivator+ icon (the crossed arm with a plus). You can invite believers or motivators who are not yet on Múra by selecting your own believer or motivator icon on your profile.";
  static const profileFive =
      "Take a selfie to update your profile picture and take a look around. Then click Dash at the top of your screen.";
  static const calendarOne =
      "The dots indicate days that have at least one action step (AS) from your goal(s) - either the ones created on your profile or a program you’re a part of. Select the date to see the AS. Similar to your track screen, double tapping the AS indicates completion; doing it again will undo the action";
  static const calendarTwo =
      "When you complete your AS for a day the date turns green. When you miss at least one you’ll have till the end of that week to make it up. If you do not, starting Monday of the believing week, those missed days turn red. ";
  static const motivatorPUMessage =
      "You can have no more than 6 motivators and 10 motivating. There are 2 types of motivators - chief and supporting. Your chiefs (or C-motivators) will be the ones contacted when you need support. You can adjust who your chiefs are anytime (the top two spots) by selecting Reorder via the arrow beside Motivators.";
  static const String motivatorRequestAcceptPUMessage = "Being a motivator is a big commitment. It’s not just by words but also by action. By accepting you are commiting to helping this villager meet their goals. You can only motivate 10 villagers and have 6 motivators at a time. Choose wisely.";
  static const dashOne =
      "Your philosophy is your guiding principle and it helps potential clients understand why you do what you do.";
  static const dashTwo =
      "Upload your one minute introductory landscape oriented video that will go at the top of your dash.";
  static const dashThree =
      "Each client gets their first experience with a program for free. There are no refunds once monthly payments begin but the client can leave the program anytime.";
  static const dashFour =
      "You can invite a Special Guest for a class, a few classes or your entire program. An SG won't be charged for that program. They will know this because upon entry instead of an orange price button the SG should see an orange join button. Invite by using the invite button inside your program";
  static const dashFive =
      "Start creating your programs and inviting clients to join. Múra only charges 10% off each client’s monthly rate (plus any transaction fees typically around 3% by Stripe). After you have served at least 1000 clients with a + rating, our cut drops to just 5%. Once you’re done creating a program go to Study next.";
  static const studyOne =
      "After you have composed your study post in the editor, add them to a clearly titled folder to keep things organized, and to help others find them easily.";
  static const studyTwo =
      "You can restrict your study to be readable by villagers who join specific programs or you can make them public (free) for anyone to view without joining any of your programs.";
  static const studyThree =
      "In the editor, the content area is made up of one default tab and a plus button to include additional tabs - up to 4.";
  static const studyFour =
      "While editing, you can highlight a phrase to reveal additional options that allows you to change font style and cite another study. Once you’re done here tap Video next.";
  static const videoOne =
      "When uploading videos, add them to a clearly titled folder to keep things organized, and to help others find them easily.";
  static const videoTwo =
      "You can go full screen on any media by double-tapping it. Do it again to revert. Tap once to reveal the information on the screen; tap again to make it disappear.";
  static const videoThree =
      "You can restrict your videos to be viewable by villagers who join specific programs or you can make them public (free) for anyone to view without joining any of your programs. Once you’re done here click Eval next.";
  static const evalHint = "Post an eval";
  static const evalOne =
      "Your clients can leave you an eval after they have completed their first experience and after they’ve paid for at least one month. Clients are eligible for just one eval per program they join.";
  static const evalTwo =
      "The old saying “first impressions matter” is true here. Although a returning client can post another eval per program joined, the client can only leave a rating on their very first eval for the specialist. Remember, your average rating seen on your Dash affects the percentage you get after you cross 1000 served clients.";
  static const evalThree = "We are ready to take you Home.";
  static const homeZero = ", Welcome Home";
  static const homeOne =
      "Whenever you return to Múra you will always begin your journey here, Home.";
  static const homeTwo =
      "You can easily access 6 key pages from here: Track, Pchat, Village, Settings, Profile, and Seek.";
  static const homeThree =
      "The Múra logo on this screen leads you to Seek, but the logo anywhere else brings you back Home. Once you’re done here click Track next";
  static const trackOne = "Here you can track your different activities.";
  static const trackTwo =
      "To the right of your screen you'll have your Action Steps (AS) from your profile for the day. You can swipe that window left or right to hide or reveal it.";
  static const trackThree =
      "Similar to how AS works on your profile calendar, you can tap it once to start working on it. Double tapping indicates completion. Repeat these actions to revert.";
  static const trackFour =
      "At the base of your screen you have your different data. You can swipe it up or down to reveal or hide it.";
  static const trackFive =
      "Your current location is used to track your activities and search for nearby seshes and programs. Once you’re done here tap the Múra logo to take you back home and then tap Pchat.";
  static const seshTrackPUMessage =
      "When the button on the data card says Go, it means the GPS is active and ready to route you to the sesh location. When it says Begin it means it is ready to track your action steps that’s to the right of the screen.";
  static const programTrackPUMessage =
      "When the button on the data card says Go, it means the GPS is active and ready to route you to the program location. When it says Begin it means it is ready to track your action steps that’s to the right of the screen.";
  static const pchatOne =
      "Send private chats to your believers and businesses here.";
  static const pchatTwo =
      "You can contact Múra here as well. Once you’re done here tap the Múra logo to take you back home and then tap Village.";
  static const villageZero = "Because at Múra it takes a Village";
  static const villageOne =
      "Find fellow villagers using the search icon at the bottom of your screen.";
  static const villageTwo =
      "Invite your friends, family and potential clients to join Múra and start working together to meet your goals.";
  static const villageThree =
      "Filter by name, date or certified star by selecting the villager’s name, post date or star. Selecting a villager’s photo in most cases takes you to their profile.";
  static const villageSix =
      "We want to establish a reputation of being the most uplifting, positive and inspiring place to be - help us uphold this. Report via the menu when something seems to violate any of our policies. And do not bcast what is in violation otherwise you too may be in violation as a result - since you are GBA in such instance. Once you’re done here tap the Múra logo to take you back home and then tap Settings - in the top right corner.";
  static const settingsPUMessage =
      "You'll find most of your account info here. You can also update your alert and privacy preferences here.";
  static const accountOne =
      "We need to ensure you are who you say you are. This verification occurs in settings at Account -> Profile -> Verification status.";
  static const accountTwo =
      "We need to ensure you can do what you say you can. Note: villagers will also be able to view a picture of this certificate/license in your program’s agenda. This verification occurs in settings at Account -> Profile -> About you.";
  static const accountThree =
      "We need to ensure you have the degree you say you have. Note: villagers will also be able to view a picture of this degree in your program’s agenda. This verification occurs in settings at Account -> Profile -> About you.";
  static const accountFour =
      "Lets set up your Payment and Payout methods so you can pay for programs you join and get paid for programs you create.";
  static const accountFive =
      "Want to limit villagers from seeing your upcoming, AS and those you believe and motivate? You can make your account private here: Privacy -> Limit villagers.";
  static const accountSix =
      " Once you’re done in settings go back home and tap the Múra logo at the center.";
  static const seshOne =
      "Sesh is a way friends and family can get together for workouts and general activities. You can also use it to tease an upcoming program, organize health talks, meet ups, seminars, community walks/races and the like - typically for free. You can create, find or join seshes in your area or anywhere in the world.";
  static const seshTwo =
      "Find a specific sesh around you by using the search box and the intensity gauges.";
  static const seshThree =
      "Reveal more information about a particular sesh including how to join by selecting the sesh.";
  static const seshFour =
      "Once you've joined a sesh you can easily find it on your profile page under Upcoming. Once you’re done here tap Program next.";
  static const programOne =
      "You can search for fitness, sports, medical, nutritional, and general health programs in your area or anywhere in the world. Only businesses, experts and trainers can create programs by using the white add button.";
  static const programTwo =
      "Find a specific program around you by using the search box and the intensity gauges. Since villagers will be able to search for programs here, it means your published programs on your dash will also appear here and vice versa.";
  static const programThree =
      "Reveal more information about a particular program including who the specialist is by clicking on the program.";
  static const programFour =
      "Once you've joined a program by selecting the orange price button, you can easily find it on your profile under Upcoming.";
  static const programFive =
      "If you believed the tour, you should now have visited all 6 main pages on Múra - Profile, Track, Pchat, Village, Settings and here, Seek. Once we return you to your profile, make sure you’ve completed your checklist (green button at the top of the screen). If you have, you shouldn’t see the checklist icon there anymore, and can start taking advantage of all the features available to you.";
  static const seshChatPUMessage =
      "You can swipe the chat screen left to get directions to the meeting spot and start tracking your activity.";
  static const programChatPUMessage =
      "You can swipe the chat screen right or left to view the program’s agenda, get directions to the program location, and see resources tied to this program.";

  static const returnToProfile = "Return to profile";
  static const takeALookAround = "Take a look around";
  static const createMyPurse = "Create my purse";
  static const verifyDegree = "Verify Degree";
  static const verifyCertLice = "Verify certificate/license";
  static const verifyIdentity = "Verify Identity";
  static const takeMe = "Take me";
  static const createProgram = "Create a program";
  static const uploadAVideo = "Upload Video";
  static const chatUpdated = 'Chat updated';
  static const chatMessageSaved = 'Chat message saved';
  static const alreadySavedthisNote = 'Already saved a copy of this note';
  static const cannotSendinNote = 'Cannot send in notepad';
  static const cannotScheduleinNote = 'Cannot schedule in notepad';
  static const saveMessageDelayMessage = "Factor in a possible 15-min delay";
  static const chatMessageUnsaved = 'Chat message unsaved';
  static const chatMessageDeleted = 'Chat message deleted';
  static const createMyPhilosophy = "Create my Philosophy";
  static const inviteFirstMotivator = "Invite my first motivator";
  static const hearHear = "Hear, Hear";
  static String zeroRouteError(bool isSesh) =>
      "We cannot find a route to your ${isSesh ? "sesh" : "program"} location on land. Ask the ${isSesh ? "oga" : "specialist"} for further assistance";

  static seshWillAutoDelete(String value) => "Sesh will auto delete in $value";
  static const String oneOnOneNumeric = "1-on-1";
  static const String programIsOnlyVirtual = "Program is now only virtual";
  static const String locationIsSetForProgram = "Location was set for program";
  static const String locationWasUpdated = "Location was updated";
  static const String intensityWasUpdated = "Intensity was updated";
  static const String timeWasUpdated = "Time was updated";
  static const String dateWasIpdated = "Date was updated";
  static const String recurrenceDaysWereUpdated =
      "Recurrence days were updated";
  static const String pTag = "P";
  static const String noteToSelf = "Note to self";
  static const String noteToClient = "Note to client";
  static const String newStudyWasAdded = "New study was added";
  static const String newVideoWasAdded = "New video was added";
  static const String loading = "Loading...";
  static String inAlpha(String text) => "$text still in alpha";
  static const areasOfSpecialty = "Areas of specialty";
  static const notApplicable = "Not Applicable";
  static const compareAccounts = "Compare Accounts";
  static const experienceSince = "Experience since?";
  static const accountSelection = "Account selection";
  static const basedInCountry = "Based in Country";
  static const pin = "Pin";
  static const residency = "Residency";
  static const fellowship = "Fellowship";
  static const reEnterPass = "Re-enter pass";
  static const fellowshipAt = "Fellowship at";
  static const residencyAt = "Residency at";
  static const completeSignup = "Complete signup";
  static const useEarliestDate = "Use earliest date if multiple";
  static const labelInfoCert = "As it appears on the certificate or license";
  static const labelInfoDegree = "Conferred degree “in” not “of”";
  static const popUpDegreeInfo =
      "“Of” is the college within the institution while “in” is the specific area of study. For instance, Bachelor’s of Arts and Sciences v. Bachelor’s in Biology. If you do not have an area of study enter the “of” value as it appears on your degree certificate.";
}
