import 'package:mura/objects/unit.dart';

import '../../controllers/firebase/user_authentication.dart';

class AppConstants {
  static const tempPassword = "1.GetReady";
  static const satellites = "satellites";
  static const business = "business";
  static const expert = "expert";
  static const family = "family";
  static const individual = "individual";
  static const trainer = "trainer";
  static const mura = "mura";
  static const phoneAlreadyExistCodeError = "phone-number-already-exists";
  static const institutionBusiness = "institution_business";
  static const companyBusiness = "company_business";
  static const organizationBusiness = "organization_business";

  static const fitnessExpert = "fitness_expert";
  static const sportsPerformanceExpert = "sports_performance_expert";
  static const medicalExpert = "medical_expert";
  static const nutritionExpert = "nutritional_expert";
  static const generalHealthExpert = "general_health_expert";
  
  static const athleticTrainer = "athletic_trainer";
  static const fitnessTrainer = "fitness_trainer";
  static const organization = "organization_business";

  static const drTitle = "dr_title";
  static const coachTitle = "coach_title";
  static const senseiTitle = "sensei_title";
  static const noneTitle = "none_title";
  static const chefTitle = "chef_title";
  static const professorTitle = "professor_title";
  static const titles = [noneTitle, drTitle, coachTitle, senseiTitle,chefTitle,professorTitle];

  static const  preferredPayout = "preferred_payout";
  static const preferredPaymentAndPayout = "preferred_payment_and_payout";
  static const preferredPayment = "preferred_payment";
  static const none = "none";
  static const patmentCard = [none,preferredPayment,preferredPayout,preferredPaymentAndPayout];

  static const users = "users";
  static const presidentLeader = "president";
  static const ceoLeader = "ceo";
  static const directorLeader = "director";
  static const managerLeader = "manager";
  static const coordinatorLeader = "coordinator";
  static const gradAssistantLeader = "grad_assistant";
  static const internLeader = "intern";
  static const leaders = "leaders";
  static const goals = "goals";
  static const completedGoals = "completed_goals";
  static const deletedGoals = "deleted_goals";
  static const goal = "goal";
  static const study = "study";
  static const video = "video";
  static const post = "post";
  static const track = "track";
  static const bcastType = "bcast_type";
  static const bcastId = "bcast_id";
  static const seshId = "sesh_id";
  static const trackData = "track_data";
  static const trackDataGA = "trackData";
  static const videoId = "video_id";
  static const studyId = "study_id";
  static const studyVideoAuthorId = "study_video_author_id";
  static const studyAuthor = "study_author";
  static const seshProgramId = "sesh_program_id";
  static const senderId = "sender_id";
  static const tagIndex = "tag_index";
  static const email = "email";
  static const notes = "notes";

  static const consumerTypes = [UserType.individual, UserType.family];
  static const providerTypes = [UserType.business, UserType.expert, UserType.trainer];
  static const businessTypes = [companyBusiness, institutionBusiness, organization];
  static const trainerTypes = [athleticTrainer, fitnessTrainer];
  static const expertTypes = [
    fitnessExpert,
    sportsPerformanceExpert,
    medicalExpert,
    nutritionExpert,
    generalHealthExpert
  ];
  static const leaderTypes = [
    presidentLeader,
    ceoLeader,
    directorLeader,
    managerLeader,
    coordinatorLeader,
    gradAssistantLeader,
    internLeader
  ];
  static List<String> consumerTypeNames = consumerTypes.map((userType) => userType.title).toList();
  static List<String> providerTypeNames = providerTypes.map((userType) => userType.title).toList();

  static const double minimumAge = 0;
  static const double minorMaxAge = 17;
  static const double nonMinorMinAge = 18;
  static const double maximumAge = 120;
  static const minPasswordLength = 8;
  static const int minTextSearchLength = 3;

  static const int villagePostCharacterLimit = 500;
  static const int maxResponseLength = 360;
  static const int maxStudyResponseLength = 360;
  static const int programTitleCharacterLimit = 30;
  static const int maxVideoDescriptionLength = 154;
  static const int studyShortDescriptionMaxLength = 20;
  static const int studyTabMaxLength = 20;
  static const int studyMaxRecommended = 10;
  static const int actionStepTitleCharacterLimit = 30;
  static const int maxProgramDescriptionLength = 360;
  static const int maxProgramWelcomeMessageLength = 360;
  static const int maxProgramHrsPerDay = 24;

  static const maxAS = 30;
  static const maxGoals = 8;
  static const maxASsets = 9;
  static const maxChiefMotivators = 2;
  static const maxTotalMotivators = 6;
  static const maxTotalMotivating = 10;

  static const maxPlusesFocuses = 10;

  static const double minEstimatedHrsPerDayPersonalProgram = 1;
  static const double maxEstimatedHrsPerDayPersonalProgram = 3;

  static const maxProgramPollQuestions = 10;
  static const maxProgramPollQuestionOptionsChoices = 10;

  static const minInADay = 1440;
  static const int weeksInAYear = 52;
  static const int daysInAYear = 365;
  static const int monthsInAYear = 12;

  static const int firstExperienceLengthInMinutes = 30;

  static const double metreToMileConversionFactor = 0.000621371;
  static const double mileToKmConversionFactor = 1.609344;

  static const deg1 = "deg_1";
  static const deg2 = "deg_2";
  static const deg3 = "deg_3";

  static const cert1 = "cert_1";
  static const cert2 = "cert_2";
  static const cert3 = "cert_3";
  static const cert4 = "cert_4";

  static const String certifications = "certifications";
  static const String degrees = "degrees";
  static const String specialties = "specialties";
  static const String fellowships = "fellowships";
  static const String residencies = "residencies";

  static const firstName = "first_name";
  static const middleInitial = "middle_initial";
  static const lastName = "last_name";
  static const firstNameLower = "first_name_lower";
  static const lastNameLower = "last_name_lower";
  static const isAdmin = "is_admin";
  static const starredMessages = "starredMessages";
  static const age = "age";
  static const gender = "sex";
  static const male = "m";
  static const female = "f";
  static const sexes = [male, female];
  static const userType = "user_type";
  static const familyType = "family_type";
  static const weight = "weight";
  static const weightUnit = "weight_unit";
  static const believers = "believers";
  static const starredLocations = "starred_locations";
  static const believing = "believing";
  static const motivators = "motivators";
  static const motivator = "motivator";
  static const motivating = "motivating";
  static const believersList = "believers_list";
  static const believingList = "believing_list";
  static const motivatorsList = "motivators_list";
  static const motivatingList = "motivating_list";
  static const pendingMotivatorRequestsReceived = "pending_motivator_requests_received";
  static const pendingMotivatorRequestsSent = "pending_motivator_requests_sent";
  static const pendingbelieveRequestsReceived = "pending_believe_requests_received";
  static const pendingbelieveRequestsSent = "pending_believe_requests_sent";
  static const pendingMotivatorInvitesReceived = "pending_motivator_invites_received";
  static const pendingMotivatorInvitesSent = "pending_motivator_invites_sent";
  static const isVerified = "is_verified";
  static const isCertified = "is_certified";
  static const isMaster = "is_master";
  static const basedInCity = "based_in_city";
  static const basedInStateRegion = "based_in_state_region";
  static const basedInPosition = "based_in_position";
  static const basedInUS = "based_in_us";
  static const expertTrainerSince = "expert_trainer_since";
  static const subType = "subtype";
  static const numLocations = "num_locations";
  static const established = "established";
  static const areaOfSpecialty  = "area_of_specialty";
  static const businessName = "business_name";
  static const credentials = "credentials";
  static const businessNameLower = "business_name_lower";
  static const abbreviatedName = "abbreviated_name";
  static const subName = "sub_name";
  static const slogan = "slogan";
  static const officeAddress = "officeAddress";
  static const seshes = "seshes";
  static const programs = "programs";
  static const firstExperiencesUsed = "first_experiences_used";
  static const believeTime = "believe_time";
  static const isMotivator = "is_motivator";
  static const isChief = "is_chief";
  static const relation = "relation";
  static const faves = "faves";
  static const favesList = "faves_list";
  static const helpedTrained = "helped_trained";
  static const evals = "evals";
  static const eval = "eval";
  static const expelled = "expelled";
  static const expiredPollsIds = "expired_polls_ids";

  static const noValue = "none";
  static const noTitleValue = "";

  static const startDate = "start_date";
  static const faveDate = "fave_date";
  static const reportDate = "report_date";
  static const videoStudyAuthor = "video_study_author";
  static const endDate = "end_date";
  static const deletedDate = "deleted_date";
  static const goalCompletedDate = "goal_completed_date";
  static const daysOfTheWeek = "days_of_the_week";
  static const frequency = "freq";
  static const occurrences = "occurrences";
  static const nextOccurrenceDateTime = "next_occurrence_date_time";
  static const sets = "sets";
  static const title = "title";
  static const seshTitle = "sesh_title";
  static const steps = "steps";
  static const groupId = "group_id";
  static const members = "members";

  static const databaseAddressDelimeter = '-';
  static const avatar = 'avatar';
  static const pdfDocument = 'document';
  static const audio = 'audio';
  static const isVnote = 'is_Vnote';
  static const audioDuration = 'audio_duration';
  static const shortDescription = 'short_description';
  static const lastMessage = 'last_message';
  static const hasUnreadMessages = 'has_unread_messsages';
  static const content = 'content';
  static const shareId = 'share_id';
  static const isInformationLine = 'is_information_line';
  static const ownerAccessOnly = 'owner_access_only';
  static const isReport = 'is_report';
  static const reportSourceType = 'report_source_type';
  static const reportSourceId = 'report_source_id';
  static const isProgramPoll = 'is_program_poll';
  static const programPollId = 'program_poll_id';
  static const studyVideoUserId = 'study_video_user_id';
  static const photo = "photo";
  static const photos = "photos";
  static const videos = "videos";
  static const dateTime = 'date_time';
  static const utcDateTime = 'utc_date_time';
  static const removeDate = 'remove_date_time';
  static const updateUtcDateTime = 'updateUtcDateTime';
  static const startTime = 'start_time';
  static const endTime = 'end_time';
  static const runTime = 'run_time';
  static const rtcToken = 'rtcToken';
  static const questions = 'questions';
  static const questionContent = 'question_content';
  static const choicesOptions = 'choices_options';
  static const index = 'index';
  static const multiSelect = 'multiselect';
  static const choiceOptionContent = 'choice_option_content';
  static const votes = 'votes';
  static const currentPollId = 'current_poll_id';
  static const nextPollId = 'next_poll_id';
  static const polls = 'polls';

  static var headers = "headers";
  static var id = "id";
  static var docId = "doc_id";
  static var originalPost = "original_post";
  static var chatId = "chat_id";
  static var isStarred = "is_starred";
  static var lastOpened = "last_opened";
  static var messages = "messages";
  static var chatType = 'chat_type';
  static var saveOrScheduleIn = 'save_or_schedule_in';
  static var author = "author";
  static var combinedId = "combined_id";
  static var filterTag = "filter_tag";
  static var isDeleted = "isDeleted";
  static var isLocked = "isLocked";
  static var isEdited = "isEdited";
  static var replyChatId = "replyChatId";
  static var taggedMembers = "tagged_members";
  static var stars = "stars";
  static var views = "views";
  static var folderIds = "folder_ids";
  static var programIds = "program_ids";
  static var helpfulVotes = "helpful_votes";
  static var unHelpfulVotes = "unhelpful_votes";
  static var studySecondaryTabListEntries = "study_secondary_tab_list_entries";
  static var studySecondaryTabChecklistEntries = "study_secondary_tab_checklist_entries";
  static var studyChecklistUsersEntries = "study_checklist_users_entries";
  static var studySecondaryTabTableEntries = "study_secondary_tab_table_entries";
  static var referencedStudyIds = "referenced_study_ids";
  static var recommendedStudys = "recommended_studys";
  static var numCited = "num_cited";
  static var studyMainTabName = "study_main_tab_name";
  static var studyMainTabContent = "study_main_tab_content";
  static var studyMainTabContentBolded = "study_main_tab_content_bolded";
  static var studyMainTabContentUnderlined = "study_main_tab_content_underlined";
  static var studyMainTabContentTitled = "study_main_tab_content_titled";
  static var studyMainTabContentItaliced = "study_main_tab_content_italiced";
  static var studyMainTabContentColoredRed = "study_main_tab_content_colored_red";
  static var studyMainTabContentColoredYellow = "study_main_tab_content_colored_yellow";
  static var studyMainTabContentColoredBlue = "study_main_tab_content_colored_blue";
  static var studyMainTabContentColoredGreen = "study_main_tab_content_colored_green";
  static var studyMainTabContentColoredOrange = "study_main_tab_content_colored_orange";
  static var studyMainTabContentStriked = "study_main_tab_content_striked";
  static var studyMainTabContentCites = "study_main_tab_content_cites";
  static var studySecondaryTabName = "study_secondary_tab_name";
  static var studySecondaryTabParagraphName = "study_secondary_tab_paragraph_name";
  static var studySecondaryTabListName = "study_secondary_tab_list_name";
  static var studySecondaryTabTableName = "study_secondary_tab_table_name";
  static var studySecondaryTabChecklistName = "study_secondary_tab_checklist_name";
  static var studySecondaryTabsTypes = "study_secondary_tabs_types";
  static var studySecondaryTabParagraphContent = "study_secondary_tab_paragraph_content";
  static var studySecondaryTabParagraphCites = "study_secondary_tab_paragraph_cites";
  static var citedByOthers = "cited_by_others";
  static var bcasts = "bcasts";
  static var reports = "reports";
  static var thumbnail = "thumbnail";
  static var participants = "participants";
  static var participantIds = "participant_ids";
  static const avgTime = "avg_time";
  static const avgDistance = "avg_distance";
  static const avgElevation = "avg_elevation";
  static const avgSpeed = "avg_speed";
  static const avgPace = "avg_pace";
  static const avgHeartRate = "avg_heart_rate";
  static const avgCalories = "avg_calories";

  static const experience = "experience";
  static const introVideo = "intro_video";
  static const trained = "trained";
  static const rating = "rating";
  static const rank = "rank";
  static const value = "value";
  static const values = "values";
  static const rows = "rows";
  static const unit = "unit";
  static const amount = "amount";
  static const completed = "completed";
  static const leanNegative = "lean_negative";
  static const negative = "negative";
  static const neutral = "neutral";
  static const leanPositive = "lean_positive";
  static const positive = "positive";
  static const philosophy = "philosophy";
  static const selfie = "selfie";
  static const identityVerificationPhoto = "identity_verification_photo";
  static const licenseCertProofPhotos = "license_cert_proof_photos";
  static const action = "action";

  static const summary = "summary";
  static const posts = "posts";
  static const reviews = "reviews";
  static const sourceUrl = "source_url";
  static const aspectRatio = "aspect_ratio";
  static const programId = "program_id";
  static const programTitle = "program_title";
  static const isEmergency = "is_emergency";
  static const firstNameEC = "first_name_ec";
  static const programJoinedDate = "program_joined_date";
  static const goalId = "goal_id";
  static const helpful = "helpful";
  static const isYour = "is your";

  static var replies = "replies";
  static var likes = "likes";
  static var shares = "shares";
  static var responseEnabled = "response_enabled";
  static var bCastEnabled = "bCast_enabled";
  static var isReplyToReply = "is_reply_to_reply";

  static var seshType = "sesh_type";
  static var virtualShortenedLink = "virtual_shortened_link";
  static var virtualLink = "virtual_link";
  static var password = "password";
  static var tags = "tags";
  static var location = "location";
  static var verifyID = "verifyID";
  static var proofCert = "proofCert";
  static var proofDegree = "proofDegree";
  static var noCert = "noCert";
  static var noDegree = "noDegree";
  static var purse = "purse";
  static var address = "address";
  static var duration = "duration";
  static var minAge = "min_age";
  static var maxAge = "max_age";
  static var forMen = "for_men";
  static var forWomen = "for_women";
  static var lowIntensity = "low_intensity";
  static var midIntensity = "mid_intensity";
  static var highIntensity = "high_intensity";
  static var isVirtual = "is_virtual";
  static var isOnlyVirtual = "is_only_virtual";
  static var isRecurring = "is_recurring";
  static var recurrenceStartDate = "recurrence_start_date";
  static var recurrenceEndDate = "recurrence_end_date";
  static var recurrenceFrequency = "recurrence_frequency";
  static var recurrenceDays = "recurrence_days";
  static var recurrenceStartDateTime = "recurrence_start_date_time";
  static var recurrenceEndDateTime = "recurrence_end_date_time";
  static var focus = "focus";
  static var isPublic = "is_public";
  static var isOpen = "is_open";
  static var purpose = "purpose";
  static var eventTicketPrice = "event_ticket_price";
  static var welcomeMessage = "welcome_message";
  static var fundGoalAmount = "fund_goal_amount";
  static var suggestedDonations = "suggested_donations";
  static var private = "private";
  static var public = "public";
  static var open = "open";
  static var inviteOnly = "invite_only";
  static var capacity = "capacity";
  static var closeWhenBegins = "close_when_begins";
  static var isGroup = "is_group";
  static var type = "type";
  static var bna = "bna";
  static var inPerson = "in_person";
  static var inGym = "in_gym";
  static var inPool = "in_pool";
  static var inStudio = "in_studio";
  static var isOutdoors = "is_outdoors";
  static var isOnField = "is_on_field";
  static var isIndoors = "is_indoors";
  static var homeVisit = "home_visit";
  static var onCourt = "on_court";
  static var description = "description";
  static var disclaimer = "disclaimer";
  static var hrsPerWeek = "hrs_per_week";
  static var hrsPerDay = "hrs_per_day";
  static var newPersonalClient = "new_personal_client";
  static var personalPlanSentToClient = "personal_plan_sent_to_client";
  static var availableFrequencies = "available_frequencies";
  static var availableDays = "available_days";
  static var availablePeriods = "available_periods";
  static var availableMornings = "available_mornings";
  static var availableAfternoons = "available_afternoons";
  static var availableEvenings = "available_evenings";
  static var groupDays = "group_days";
  static var groupGoal = "group_goal";
  static var pluses = "pluses";
  static var originalRate = "original_rate";
  static var finalRate = "final_rate";
  static var tie = "tie";
  static const linkedStudyPosts = "linked_study_posts";
  static const linkedVideos = "linked_videos";
  static const morning = "morning";
  static const afternoon = "afternoon";
  static const evening = "evening";
  static const daily = "daily";
  static const weekly = "weekly";
  static const biweekly = "biweekly";
  static const triweekly = "triweekly";
  static const monthly = "monthly";
  static const personal = "personal";
  static const group = "group";
  static const isDraft = "is_draft";
  static const isOpenChat = "is_open_chat";
  static const seshModeNearest = "sesh_mode_nearest";
  static const seshModeSoonest = "sesh_mode_soonest";
  static const seshModeShortest = "sesh_mode_shortest";
  static const seshModeFolks = "sesh_mode_folks";
  static const seshModeEvent = "sesh_mode_event";
  static const seshModeFundraiser = "sesh_mode_fundraiser";
  static const programModeInPerson = "program_mode_in_person";
  static const programModeGroup = "program_mode_group";
  static const programModePersonal = "program_mode_personal";
  static const programModeVirtual = "program_mode_virtual";
  static const programModeInGym = "program_mode_in_gym";
  static const programModeInPool = "program_mode_in_pool";
  static const programModeInStudio = "program_mode_in_studio";
  static const programModeIsOutdoors = "program_mode_is_outdoors";
  static const programModeIsOnField = "program_mode_is_on_field";
  static const programModeIsIndoors = "program_mode_is_indoors";
  static const programModeHomeVisit = "program_mode_home_visit";
  static const programModeOnCourt = "program_mode_on_court";
  static const text = "text";
  static const onTap = "on_tap";
  static const website = "website";
  static const linkedIn = "linkedin";
  static const instagram = "instagram";
  static const facebook = "facebook";
  static const wikipedia = "wikipedia";
  static const twitter = "twitter";
  static const tikTok = "tiktok";
  static const youTube = "youtube";
  static const snapchat = "snapchat";
  static const socialLinks = "social_links";
  static const infoSeries = "info_series";
  static const checklist = "checklist";
  static const calendar = "calendar";
  static const dash = "dash";
  static const presence = "presence";
  static const lastSeen = "last_seen";
  static const dateJoinedChat = "date_joined_chat";
  static const dateleaveChat = "date_leave_chat";
  static const isSpecialGuest = "is_special_guest";
  static const specialGuests = "special_guests";
  static const specialGuest = "special_guest";
  static const inviteNoteMessage = 'Hey, come join me on Múra.';
  static const invitedSpecialGuests = "invited_special_guests";
  static const invitedSpecialGuest = "invited_special_guest";
  static const programInvites = "program_invites";
  static const programSGInvites = "program_sg_invites";
  static const villagePost = "village_post";
  static const villagePostResponse = "village_post_response";
  static const dateJoinedMura = "date_joined_mura";
  static const studyFolders = "study_folders";
  static const videoFolders = "video_folders";
  static const recentlyViewedVideos = "recently_viewed_videos";
  static const recentlyViewedStudys = "recently_viewed_studys";
  static const start = "start";
  static const status = "status";
  static const end = "end";
  static const selection = "selection";
  static const healthCard = "health_card";

  static var circle = "circle";

  static var callerTitleName ="caller_title_name";
  static var callerId = "caller_id";
  static var callerFirstname = "caller_first_name";
  static var callerLastname = "caller_last_name";
  static var callerTitle = "caller_title";
  static var callerPic = "caller_pic";
  static var receiverId = "receiver_id";
  static var receiverFirstname = "receiver_first_name";
  static var receiverLastname = "receiver_last_name";
  static var receiverTitle = "receiver_title";
  static var receiverPic = "receiver_pic";
  static var channelId = "channel_id";
  static var hasDialed = "has_dialed";
  static var callType = "call_type";
  static var callId = "call_id";
  static var callCreateTime = "call_create_time";
  static var call = "call";
  static var receiverName = "receiver_name";

  static var dateDelimeter = "/";
  static var timeDelimeter = ":";

  static double horizontalVillageAspectRatio = 9 / 16;
  static double verticalVillageAspectRatio = 5 / 4;

  static var idDelimeter = "-";

  static const home = "home";
  static const program = "program";
  static const deletedProgram = "Deleted_programs";
  static const sesh = "sesh";
  static const train = "train";
  static const profile = "profile";
  static const pchat = "pchat";
  static const pChatField = "Pchat";
  static const villagePostFlexed = "villagePostFlexed";
  static const villagePostResponded = "villagePostResponded";
  static const villageResponseReplied = "villageResponseReplied";
  static const villagePostBcasted = "villagePostBcasted";
  static const videoCommented = "videoCommented";
  static const videoQuestioned = "videoQuestioned";
  static const videoCommentReplied = "videoCommentReplied";
  static const videoQuestionReplied = "videoQuestionReplied";
  static const videoBcasted = "videoBcasted";
  static const studyCommented = "studyCommented";
  static const studyQuestioned = "studyQuestioned";
  static const studyCommentReplied = "studyCommentReplied";
  static const studyQuestionReplied = "studyQuestionReplied";
  static const studyBcasted = "studyBcasted";

  static const programStudyPostAdded = "programStudyPostAdded";
  static const programVideoUploaded = "programVideoUploaded";

  static const upcoming = "Upcoming";
  static const village = "village";
  static const settings = "settings";
  static const account = "account";
  static const seshchat = "seshchat";
  static const seshTrack = "seshtrack";
  static const seshSeek = "seshSeek";
  static const programSeek = "programSeek";
  static const goToProfile = "goToProfile";
  static const dashPopUp = "dashPopUp";
  static const programChat = "programchat";
  static const programTrack = "programtrack";
  static const homeProfile = [home, profile];
  static const seshProgram = [sesh, program];

  static const restrictionType = "restriction_type";
  static const restrictionImposedBy = "restriction_imposed_by";
  static const profileRestriction = "profile_restriction";
  static const isPrivate = "is_private";
  static const goalsCompletedSinceLastSignOn = "goals_completed_since_last_sign_on";

  // Units
  static const milligram = "milligram";
  static const gram = "gram";
  static const kilogram = "kilogram";
  static const pound = "pound";
  static const ounce = "ounce";
  static const liter = "liter";
  static const calorie = "calorie";
  static const mile = "mile";
  static const centimeter = "centimeter";
  static const meter = "meter";
  static const kilometer = "kilometer";
  static const second = "second";
  static const minute = "minute";
  static const hour = "hour";
  static const year = "year";
  static const step = "step";
  static const fahrenheit = "fahrenheit";
  static const celsius = "celsius";
  static const feet = "feet";
  static const inch = "inch";
  static const trackBeginTimerLength = 3;
  static const double highIntensityMets = 8;
  static const double midIntensityMets = 6.5;
  static const double lowIntensityMets = 5;
  static const double defaultUserWeightKg = 62;
  static double defaultUserWeightLb =
      UnitConversions.conversion(UnitType.kg, UnitType.lb, defaultUserWeightKg);
  static const kg = "kg";
  static const lbs = "lbs";

  // Track Draggables
  static const time = "time";
  static const distance = "distance";
  static const speed = "speed";
  static const elevation = "elevation";
  static const pace = "pace";
  static const calories = "calories";
  static const isExpelled = "is_expelled";
  static const startedTracking = "started_tracking";
  static const selectedStepId = "selected_step_id";
  static const userId = "user_id";
  static const motivatorId = "motivator_id";
  static const requestorId = "requestor_id";
  static const emailUserId = "userId";
  static const otp = "otp";
  static const userFirstName = "userFirstName";
  static const userLastName = "userLastName";
  static const userEmail = "userEmail";
  static const sendEmailVerificationOTP = "sendEmailVerificationOTP";
  static const verifyEmailOTP = "verifyEmailOTP";
  static const tag = "tag";
  static const name = "name";
  static const isUploaded = "isUploaded";
  static const hasError = "has_Error";
  static const heartRate = "heartRate";
  static const maxSpeed = "max_speed";
  static const maxElevation = "max_elevation";
  static const maxHeartRate = "heart_rate";
  static const actionStep = "action_step";

  //Google Maps API
  static const googleMapsPlaceURL = "https://maps.googleapis.com/maps/api/place";
  static const googleMapsAddressLookUp = "https://maps.googleapis.com/maps/api/geocode/json?";
  static const details = "details";
  static const json = "json";
  static const autocomplete = "autocomplete";
  static const result = "result";
  static const results = "results";
  static const geometry = "geometry";
  static const addressComponents = "address_components";
  static const types = "types";
  static const locality = "locality";
  static const formattedAddress = "formatted_address";
  static const administrativeAreaLevel = "administrative_area_level_1";
  static const country = "country";
  static const alpha2Code = "alpha2Code";
  static const state = "state";
  static const city = "city";
  static const countryCode = "country_code";
  static const unitedStates = "united states";
  static const longName = "long_name";
  static const shortName = "short_name";
  static const us = "US";
  static const lat = "lat";
  static const lng = "lng";
  static const placeId = "place_id";
  static const longtitude = "longtitude";
  static const latitude = "latitude";
  static const input = "input";
  static const predictions = "predictions";
  static const key = "key";
  static const sessiontoken = "sessiontoken";
  static const structuredFormatting = "structured_formatting";
  static const mainText = "main_text";
  static const secondaryText = "secondary_text";
  static const isGroupChat = "is_group_chat";
  static const lastOpenedList = "last_opened_list";
  static const isActive = "is_active";
  static const isMuraChat = "is_mura_chat";

  static const target = "target";
  static const media = "media";
  static const image = "image";
  static const source = "source";
  static const before = "before";
  static const after = "after";
  static const beforeAfter = "before_after";
  static const numReplies = "num_replies";

  static const maxVideoLengthInMinsProfile = 15;
  static const maxVideoLengthInMinsVillage = 3;

  static const joinedSeshes = "joined_seshes";
  static const joinedPrograms = "joined_programs";

  //Health Card
  static const dateOfBirth = "date_of_birth";
  static const height = "height";
  static const heightUnit = "height_unit";
  static const heartCondition = "heart_condition";
  static const chestPainDuringActivity = "chest_pain_during_activity";
  static const chestPainAtRest = "chest_pain_at_rest";
  static const dizzyLossOfConscious = "dizzy_loss_of_conscious";
  static const boneOrJointProblem = "bone_or_joint_problem";
  static const drugsForBPOrHeartCondition = "drugs_for_bp_or_heart_condition";
  static const healthCardAddComments = "health_card_additional_comments";
  static const healthCardWAICChecked = "health_card_waic_checked";
  static const healthCardConversionRateChecked = "health_card_conversion_rate_checked";
  static const healthCardEmergencyContact = "health_card_emergency_contact";
  static const deepHealthCards = "deep_health_cards";
  static const skyHealthCards = "sky_health_cards";
  static const basicsVisibleFields = "basics_visible_fields";

  static const String ageYrOldInputSuffix = "yr old";
  static const String dayOfWeek = "day_of_week";
  static const String occurrenceList = "occurrence_list";

  static const double thickWhiteBorderWidth = 4;
  static const double thinBorderWidth = 2;
  static const double vaudeoCallAvatarBorderWidth = 6;
  static const double dialogValidationErrorHeight = 25;

  static const String currency = 'currency';
  static const String basedInCountry = "based_in_country";
  static const String personalProgramStage = "personal_program_stage";
  static const String body = "body";
  static const String boldedPhrases = "bolded_phrases";
  static const String alreadyRead = "already_read";
  static const String isRequest = "is_request";
  static const String isQuestion = "is_question";
  static const String isResolved = "is_resolved";
  static const String acceptAction = "accept_action";
  static const String declineAction = "decline_action";
  static const String confirmAction = "confirm_action";
  static const String notificationType = "notification_type";
  static const String onClickAction = "on_click_action";
  static const String missedCall ="missed_call";
  static const String onImageClickAction = "on_image_click_action";
  static const String actionArguments = "action_arguments";
  static const String timestamp = "timestamp";
  static const String endDateTime = "end_date_time";
  static const String skipped = "skipped";
  static const String dateTimePlanAccepted = "date_time_plan_accepted";
  static const String numPreviousFEsUsed = "num_previous_fes_used";
  static const String firstExperienceList = "first_experience_list";
  static const String feListType = "fe_list_type";
  static const String seshInvitesList = "sesh_invites";
  static const String notAcceptingbelievers = "not_accepting_believers";
  static const String starredMemberId = "starred_member_id";
  static const String notAcceptingMotivatorRequests = "not_accepting_motivators_requests";
  static const String geopoint = "geopoint";
  static const String accessibleTo = "accessible_to";
  static const String defaultRelation = "friend";
  static const String defaultNote = "Hey, come join me on Múra.";
  static const String phoneNumber = "phone_number";
  static const String phoneInfo = "phone_info";
  static const String responseId = "response_id";
  static const String authorId = "author_id";
  static const String authorFirstName = "author_first_name";
  static const String authorLastName = "author_last_name";
  static const String createdOn = "created_on";
  static const String monthlyOccurrenceType = "monthly_occurrence_type";
  static const String acceptDeclineStatus = "accept_decline_status";
  static const String personalPlanNotifId = "personal_plan_notif_id";
  static const String recurrenceStartTime = "recurrence_start_time";
  static const String recurrenceEndTime = "recurrence_end_time";
  static const String note = "note";
  static const String date = "date";
  static const String count = "count";
  static const String programsJoinedCountList = "programs_joined_count_list";
  static const String pin = "pin";

  static const double disabledOpacity = 0.4;
  static const int maxASNoteLength = 60;
  static const int maxPhilosophyLength = 100;
  static const Duration editWindow = Duration(minutes: 5);
  static const Duration evalEditWindow = Duration(minutes: 15);
  static const Duration deleteWindow = Duration(minutes: 15);
  static const Duration posteditWindow = Duration(minutes: 15);
  static const Duration postdeleteWindow = Duration(hours: 24);
  static const Duration longSureAction = Duration(seconds: 5);
  static const Duration reverseAction = Duration(seconds:2);
  static const Duration longReverseAction = Duration(seconds:4);
  static const Duration filterPerDate = Duration(hours:24);
  static const Duration quickAnimationDuration = Duration(milliseconds:200);
  static const Duration animationDuration = Duration(milliseconds:500);
  static const Duration waitUntilDelete = Duration(seconds:3);
  static const Duration waitUntilLogin = Duration(milliseconds:500);

  // FOR DEV/DEBUG
  static const errorFetchingGroupAverages = "Error fetching group averages";
  static const googleAPIKey = "AIzaSyB1Bm8XrvWY3pFfs1YUKBhRQSQtnGeUCqA";
  static const fcmToken = "fcm_token";
  static const muraAccountId = "k1opzD1RE5ejbjaFKUbgVOZw3qq2";
  static const openWeatherAPIKey = "0b3540916d6b74eeefee839e9661483f";
  static const exchangeRateHost = 'api.exchangerate.host';
  static const exchangeRateAccessKey = 'd4cf52be0785748632ed43952da68ab2';

  static String agoraTokenServerUrl(String channelId, String userId) {
    return 'https://us-central1-mura-75a85.cloudfunctions.net/agoratokenserver/rtc/$channelId/publisher/userAccount/$userId/';
  }

  static const Map<String, String> countriesMap = {
    'AF': 'AFG', 'AX': 'ALA', 'AL': 'ALB', 'DZ': 'DZA', 'AS': 'ASM', 'AD': 'AND', 'AO': 'AGO', 'AI': 'AIA', 'AQ': 'ATA', 'AG': 'ATG',
    'AR': 'ARG', 'AM': 'ARM', 'AW': 'ABW', 'AU': 'AUS', 'AT': 'AUT', 'AZ': 'AZE', 'BS': 'BHS', 'BH': 'BHR', 'BD': 'BGD', 'BB': 'BRB',
    'BY': 'BLR', 'BE': 'BEL', 'BZ': 'BLZ', 'BJ': 'BEN', 'BM': 'BMU', 'BT': 'BTN', 'BO': 'BOL', 'BQ': 'BES', 'BA': 'BIH', 'BW': 'BWA',
    'BV': 'BVT', 'BR': 'BRA', 'IO': 'IOT', 'BN': 'BRN', 'BG': 'BGR', 'BF': 'BFA', 'BI': 'BDI', 'CV': 'CPV', 'KH': 'KHM', 'CM': 'CMR',
    'CA': 'CAN', 'KY': 'CYM', 'CF': 'CAF', 'TD': 'TCD', 'CL': 'CHL', 'CN': 'CHN', 'CX': 'CXR', 'CC': 'CCK', 'CO': 'COL', 'KM': 'COM',
    'CG': 'COG', 'CD': 'COD', 'CK': 'COK', 'CR': 'CRI', 'CI': 'CIV', 'HR': 'HRV', 'CU': 'CUB', 'CW': 'CUW', 'CY': 'CYP', 'CZ': 'CZE',
    'DK': 'DNK', 'DJ': 'DJI', 'DM': 'DMA', 'DO': 'DOM', 'EC': 'ECU', 'EG': 'EGY', 'SV': 'SLV', 'GQ': 'GNQ', 'ER': 'ERI', 'EE': 'EST',
    'ET': 'ETH', 'FK': 'FLK', 'FO': 'FRO', 'FJ': 'FJI', 'FI': 'FIN', 'FR': 'FRA', 'GF': 'GUF', 'PF': 'PYF', 'TF': 'ATF', 'GA': 'GAB',
    'GM': 'GMB', 'GE': 'GEO', 'DE': 'DEU', 'GH': 'GHA', 'GI': 'GIB', 'GR': 'GRC', 'GL': 'GRL', 'GD': 'GRD', 'GP': 'GLP', 'GU': 'GUM',
    'GT': 'GTM', 'GG': 'GGY', 'GN': 'GIN', 'GW': 'GNB', 'GY': 'GUY', 'HT': 'HTI', 'HM': 'HMD', 'VA': 'VAT', 'HN': 'HND', 'HK': 'HKG',
    'HU': 'HUN', 'IS': 'ISL', 'IN': 'IND', 'ID': 'IDN', 'IR': 'IRN', 'IQ': 'IRQ', 'IE': 'IRL', 'IM': 'IMN', 'IL': 'ISR', 'IT': 'ITA',
    'JM': 'JAM', 'JP': 'JPN', 'JE': 'JEY', 'JO': 'JOR', 'KZ': 'KAZ', 'KE': 'KEN', 'KI': 'KIR', 'KP': 'PRK', 'KR': 'KOR', 'KW': 'KWT',
    'KG': 'KGZ', 'LA': 'LAO', 'LV': 'LVA', 'LB': 'LBN', 'LS': 'LSO', 'LR': 'LBR', 'LY': 'LBY', 'LI': 'LIE', 'LT': 'LTU', 'LU': 'LUX',
    'MO': 'MAC', 'MK': 'MKD', 'MG': 'MDG', 'MW': 'MWI', 'MY': 'MYS', 'MV': 'MDV', 'ML': 'MLI', 'MT': 'MLT', 'MH': 'MHL', 'MQ': 'MTQ',
    'MR': 'MRT', 'MU': 'MUS', 'YT': 'MYT', 'MX': 'MEX', 'FM': 'FSM', 'MD': 'MDA', 'MC': 'MCO', 'MN': 'MNG', 'ME': 'MNE', 'MS': 'MSR',
    'MA': 'MAR', 'MZ': 'MOZ', 'MM': 'MMR', 'NA': 'NAM', 'NR': 'NRU', 'NP': 'NPL', 'NL': 'NLD', 'NC': 'NCL', 'NZ': 'NZL', 'NI': 'NIC',
    'NE': 'NER', 'NG': 'NGA', 'NU': 'NIU', 'NF': 'NFK', 'MP': 'MNP', 'NO': 'NOR', 'OM': 'OMN', 'PK': 'PAK', 'PW': 'PLW', 'PS': 'PSE',
    'PA': 'PAN', 'PG': 'PNG', 'PY': 'PRY', 'PE': 'PER', 'PH': 'PHL', 'PN': 'PCN', 'PL': 'POL', 'PT': 'PRT', 'PR': 'PRI', 'QA': 'QAT',
    'RE': 'REU', 'RO': 'ROU', 'RU': 'RUS', 'RW': 'RWA', 'BL': 'BLM', 'SH': 'SHN', 'KN': 'KNA', 'LC': 'LCA', 'MF': 'MAF', 'PM': 'SPM',
    'VC': 'VCT', 'WS': 'WSM', 'SM': 'SMR', 'ST': 'STP', 'SA': 'SAU', 'SN': 'SEN', 'RS': 'SRB', 'SC': 'SYC', 'SL': 'SLE', 'SG': 'SGP',
    'SX': 'SXM', 'SK': 'SVK', 'SI': 'SVN', 'SB': 'SLB', 'SO': 'SOM', 'ZA': 'ZAF', 'GS': 'SGS', 'SS': 'SSD', 'ES': 'ESP', 'LK': 'LKA',
    'SD': 'SDN', 'SR': 'SUR', 'SJ': 'SJM', 'SZ': 'SWZ', 'SE': 'SWE', 'CH': 'CHE', 'SY': 'SYR', 'TW': 'TWN', 'TJ': 'TJK', 'TZ': 'TZA',
    'TH': 'THA', 'TL': 'TLS', 'TG': 'TGO', 'TK': 'TKL', 'TO': 'TON', 'TT': 'TTO', 'TN': 'TUN', 'TR': 'TUR', 'TM': 'TKM', 'TC': 'TCA',
    'TV': 'TUV', 'UG': 'UGA', 'UA': 'UKR', 'AE': 'ARE', 'GB': 'GBR', 'US': 'USA', 'UM': 'UMI', 'UY': 'URY', 'UZ': 'UZB', 'VU': 'VUT',
    'VE': 'VEN', 'VN': 'VNM', 'VG': 'VGB', 'VI': 'VIR', 'WF': 'WLF', 'EH': 'ESH', 'YE': 'YEM', 'ZM': 'ZMB', 'ZW': 'ZWE'
  };

  static const Set<String> supportedStripeCurrencies = {
    'USD', 'AED', 'AFN', 'ALL', 'AMD', 'AOA', 'ARS', 'AUD', 'AWG', 'AZN', 'BAM', 'BBD', 'BDT', 'BGN', 'BIF', 'BMD', 'BND', 'BOB',
    'BRL', 'BSD', 'BWP', 'BYN', 'BZD', 'CAD', 'CDF', 'CHF', 'CLP', 'CNY', 'COP', 'CRC', 'CVE', 'CZK', 'DJF', 'DKK', 'DOP', 'DZD', 'EGP',
    'ETB', 'EUR', 'FJD', 'FKP', 'GBP', 'GEL', 'GIP', 'GMD', 'GNF','GTQ', 'GYD', 'HKD', 'HNL', 'HTG', 'HUF', 'IDR', 'ILS', 'INR', 'ISK',
    'JMD', 'JPY', 'KES', 'KGS', 'KHR', 'KMF', 'KRW', 'KYD', 'KZT', 'LAK', 'LBP', 'LKR', 'LRD', 'LSL', 'MAD', 'MDL', 'MGA', 'MKD','MMK',
    'MNT', 'MOP', 'MUR', 'MVR', 'MWK', 'MXN', 'MYR', 'MZN', 'NAD','NGN', 'NIO', 'NOK', 'NPR', 'NZD', 'PAB', 'PEN', 'PGK', 'PHP', 'PKR',
    'PLN', 'PYG', 'QAR', 'RON', 'RSD', 'RUB', 'RWF', 'SAR', 'SBD', 'SCR', 'SEK', 'SGD', 'SHP', 'SLL', 'SOS', 'SRD', 'STD', 'SZL', 'THB', 
    'TJS', 'TOP', 'TRY', 'TTD', 'TWD', 'TZS', 'UAH', 'UGX', 'UYU', 'UZS', 'VND', 'VUV', 'WST', 'XAF', 'XCD', 'ANG', 'XOF', 'XPF', 'YER', 
    'ZAR', 'ZMW',
  };

  static const Map<String, String> currenciesWithDollarSymbol = {
    'USD': 'US\$', 'AUD': 'A\$', 'CAD': 'C\$', 'NZD': 'NZ\$', 'SGD': 'S\$', 'HKD': 'HK\$', 'MXN': 'Mex\$', 'ARS':  'Arg\$', 'CLP': 'Ch\$',
    'COP': 'Col\$', 'UYU': 'U\$', 'BBD': 'Bds\$', 'BZD': 'BZ\$', 'BSD': 'B\$', 'BMD': 'Ber\$', 'TTD': 'TT\$', 'GYD': 'G\$', 'JMD': 'J\$',
    'KYD': 'CI\$', 'NAD': 'N\$', 'SBD': 'SI\$', 'SRD': 'SRD','XCD': 'EC\$', 'FJD': 'FJ\$', 'LRD': 'L\$', 'MOP': 'MOP\$', 'WST': 'WS\$'
  };

  static const Map<String, String> formattedCurrencies = {
    'CNY': 'CN¥', 'JPY': 'JP¥', 'AFN': 'Af', 'AMD': '֏', 'AWG': 'ƒ', 'AZN': '₼', 'BGN': 'лв', 'BYN': 'Rbls', 'CVE': 'Esc', 'ETB': 'Br',
    'FKP': 'p', 'GEL': ' ₾', 'GIP': 'p', 'GMD': 'D', 'GNF': 'F', 'HTG': 'G', 'KGS': 'Lei', 'KHR': '៛', 'KMF': 'F', 'LBP': '£L', 'LSL': 'M',
    'MDL': 'lei', 'MKD': 'ден', 'MMK':'Ks', 'MWK': 'K', 'MZN': 'Mt', 'PGK': 'K', 'TJS': 'SM', 'TRY': '₺', 'UGX': 'USh', 'VUV': 'VT', 'ANG': 'ƒ',
    'XPF': 'F', 'YER': 'YRIs', 'ZMW': 'K', 'PYG': '₲', 'QAR': 'QR', 'RON': 'lei', 'RWF': 'RWF', 'SCR': 'Rs', 'SLL': 'Le', 'SOS': 'Sl.Sh', 'SZL': 'E'
  };
}
