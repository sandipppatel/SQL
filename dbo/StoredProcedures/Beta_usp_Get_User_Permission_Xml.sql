        
CREATE PROCEDURE [dbo].[Beta_usp_Get_User_Permission_Xml]        
-- =============================================        
-- Author:  Haresh Kyada        
-- Create date: 23-08-2014        
-- Description:get usp_Get_User_Permission by Id to genrate UserEmail        
-- Parameters : Exec [Beta_usp_Get_User_Permission_Xml] 12476        
--update History        
--| 1     | Haresh Kyada| 14-AUG-2025  | RangamWorks Group policy apply for role          
-- =============================================        
 -- Add the parameters for the stored procedure here         
 @UserID int =0         
AS        
BEGIN        
 BEGIN TRY        
  IF OBJECT_ID('tempdb..#Permit') is not null        
   BEGIN        
    DROP Table #Permit         
   END        
        
   DECLARE @PermissionID INT;        
        
   SELECT @PermissionID = PermissionID        
   FROM UserPermission WITH (NOLOCK)        
   WHERE UserID = @UserID        
     AND PermissionID = (        
     SELECT KeyValue        
     FROM AppConfig WITH (NOLOCK)        
     WHERE KeyText = 'RangamWorks-Groups'        
     );        
        
        
   SELECT  PermissionID,WebArea,        
   Substring(PermissionDescription, 1,Charindex('-', PermissionDescription)-1) as ControllerName        
   ,Substring(PermissionDescription, Charindex('-', PermissionDescription)+1, LEN(PermissionDescription)) as  ActionName        
    into #Permit FROM Permission PS        
      WHERE permissionID in         
       ( SELECT PermissionID FROM UserPermission WITH(NOLOCK) WHERE userID=@UserID         
        UNION        
       SELECT PermissionID FROM RolePermission WITH(NOLOCK) WHERE  RoleID         
        IN(SELECT RoleID FROM UserRoles WITH(NOLOCK) WHERE userID=@UserID)         
       )          
           
          
 --  IF @PermissionID > 0        
 --  BEGIN        
 --   DELETE FROM #Permit        
 --   WHERE ControllerName+'-'+ActionName IN (        
 --    'Skill-GetAll',        
 --    'Skill-Search',        
 --    'Skill-Details',        
 --    'Skill-Save',        
 --    'Skill-Delete',        
 --    'Cab-GetAll',        
 --    'Cab-Search',        
 --    'Feedback-GetAll',        
 --    'Feedback-Search',        
 --    'Feedback-Details',        
 --    'UserProfile-RangamIntranet',        
 --    'Cab-DownloadSingleFile',        
 --    'Feedback-GetFile',        
 --    'Feedback-DownloadSingleFile',        
 --    'Client-GetAll',        
 --    'Client-Details',        
 --    'Client-GetAllDoAndDont',        
 --    'Vendor-GetAll',        
 --    'Vendor-Search',        
 --    'Vendor-Details',        
 --    'Vendor-Save',        
 --    'Cab-FeedbackStatusDisable',        
 --    'Candidate-Create',        
 --    'Vendor-Emails',        
 --    'Vendor-Read',        
 --    'Vendor-Compose',        
 --    'Vendor-Forward',        
 --    'Vendor-Send',        
 --    'RequirementIdentical-ExactMatch',        
 --    'RequirementIdentical-BroadMatch',        
 --    'RequirementIdentical-SimillarMatch',        
 --    'RequirementIdentical-PharseMatch',        
 --    'RequirementIdentical-SimilarCandidate',        
 --    'RequirementIdentical-AdvancedMatch',        
 --    'RequirementIdentical-MatchReset',        
 --    'Import-Requirement',        
 --    'Notification-GetAll',        
 --    'Notification-ResumeReview',        
 --    'Notification-Search',        
 --    'Notification-Reset',        
 --    'Notification-Read',        
 --    'Import-Candidate',        
 --    'Import-JobSeeker',        
 --    'Client-GetGeneralDocumentContent',        
 --    --'Email-Inbox',        
 --    --'Email-Outbox',        
 --    --'Email-Search',        
 --    --'Email-SearchOutBox',        
 --    --'Email-MoveEmail',        
 --    'UserProfile-HelpDesk',        
 --    'Vendor-GetAttachmentFiles',        
 --    'UserProfile-Survey',        
 --    'ReasonForStages-GetAll',        
 --    'ReasonForStages-Search',        
 --    'ReasonForStages-Details',        
 --    'ReasonForStages-Save',        
 --    'ReasonForStages-Delete',        
 --    'ReasonForTermination-Search',        
 --    'ReasonForTermination-Details',        
 --    'ReasonForTermination-Save',        
 --    'ReasonForTermination-Delete',        
 --    'Dashboard-HiredCandidateHeatmap',        
 --    'HumanResource-HotlistConsultants',        
 --    'InsuranceType-GetAll',        
 --    'InsuranceType-Details',        
 --    'InsuranceType-Save',        
 --    'InsuranceType-Delete',        
 --    'KPIConfig-GetAllKPIConfig',        
 --    'KPIConfig-Search',        
 --    'KPIConfig-CreateKPIConfig',        
 --    'KPIConfig-EditKPIConfig',        
 --    'KPIConfig-GetAllTRKPIConfig',        
 --    'KPIConfig-SearchTRKPI',        
 --    'KPIConfig-CreateTRKPIConfig',        
 --    'KPIConfig-EditTRKPIConfig',        
 --    'ReasonForDeclination-GetAll',        
 --    'ReasonForDeclination-Search',        
 --    'ReasonForDeclination-Details',        
 --    'ReasonForDeclination-Save',        
 --    'ReasonForDeclination-Delete',        
 --    'ReasonForNotHired-GetAll',        
 --    'ReasonForNotHired-Search',        
 --    'ReasonForNotHired-Details',        
 --    'ReasonForNotHired-Save',        
 --    'ReasonForNotHired-Delete',        
 --    'Smart-Recruiter',        
 --    'Requirement-SmartUser',        
 --    'Client-AddAM',        
 --    'Case-CandidateCase',        
 --    'Case-TeamMemberCase',        
 --    'Case-NewRequest',        
 --    'Case-GetAllTeamMember',        
 --    'Case-GetAllCandidateCase',        
 --    'PriorityCategory-GetAll',        
 --    'PriorityCategory-Search',        
 --    'PriorityCategory-Details',        
 --    'PriorityCategory-Save',        
 --    'PriorityCategory-Delete',        
 --    'Case-CreatedByMe',        
 --    'Case-AssignToMe',        
 --    'Client-GetAllPlayBookDocuments',        
 --    'Client-SearchPlayBookDocument',        
 --    'Client-GetAttachmentFiles',        
 --    'Client-GetAllIntakeOrSpotlightCallNotes',        
 --    'Client-SaveClientIntakeCallRequirementDetails',        
 --    'Client-UpdatePrimaryVM',        
 --    'Candidate-IndexGlobal',        
 --    'Case-EmailMarketinToolAutoLogin',        
 --    'ExternalAPI-TSCSearch',        
 --    'Ticket-Index',        
 --    'Candidate-CareerBuilderSearch',        
 --    'Candidate-CareerBuilderGetAll',        
 --    'Candidate-CareerBuilderView',        
 --    'Candidate-MonsterSearch',        
 --    'Candidate-MonsterGetAll',        
 --    'Candidate-MonsterView',        
 --    'Import-BulkUploadResume',        
 --    'Import-BulkUploadResumes',      
 -- 'ClubDashboard-Calls',      
 -- 'ClubDashboard-MailSent',      
 -- 'ClubDashboard-Shortlisted',      
 -- 'ClubDashboard-Interview',      
 -- 'ClubDashboard-InterviewRequest',      
 -- 'ClubDashboard-InterviewCompleted',      
 -- 'ClubDashboard-Onboarding',      
 -- 'ClubDashboard-OfferAccepted',      
 -- 'ClubDashboard-Hired',      
 -- 'ClubDashboard-NegativeStart',      
 -- 'ClubDashboard-Concluded',      
 -- 'ClubDashboard-NewRequirement',      
 -- 'ClubDashboard-Dashboard',      
 -- 'Report-Analytics',      
 --'Report-BulkImportProfileReportV2',      
 --'Report-BulkImportProfileReportV2Filter',      
 --'Report-BulkImportProfileReportV2Export',      
 --'Report-WriteWithAIReport',      
 --'Report-WriteWithAIReportFilter',      
 --'Report-WriteWithAIReportExport',      
 --'Report-UserSurvey',      
 --'Report-SurveyFilter',      
 --'Report-UserSurveySub',      
 --'Report-GetUserSurvey',      
 --'Report-UserSurveyExport',      
 --'Report-RequirementStatusUpdate',      
 --'Report-RequirementStatusUpdateFilter',      
 --'Report-RequirementStatusUpdateExport',      
 --'Report-FollowUpEmail',      
 --'Report-EqualEmploymentOpportunity',      
 --'Report-UserPerformance',      
 --'Report-UserPerformanceFilter',      
 --'Report-UserPerformanceExport',      
 --'Report-PortalUsages',      
 --'Report-PortalUsagesFilter',      
 --'Report-BulkImportProfileReport',      
 --'Report-BulkImportProfileReportFilter',      
 --'Report-BulkImportProfileReportExport',      
 --'Report-SearchAssociatePerformance',      
 --'Report-SearchAssociatePerformanceExport',      
 --'Report-ActionWise',      
 --'Report-ActionWiseFilter',      
 --'Report-ActionWiseExport',      
 --'Report-InterviewStatistics',      
 --'Report-InterviewStatisticsFilter',      
 --'Report-InterviewStatisticsExport',      
 --'Report-RoleWiseStatistics',      
 --'Report-RoleWiseStatisticsFilter',      
 --'Report-RoleWiseStatisticsExport',      
 --'SourceProsBoard-GetGraph',      
 --'SourceProsBoard-GetRatioImprovement',      
 --'SourceProsBoard-GetCandidatesSurvey',      
 --'SourceProsBoard-GetOfferStage',      
 --'SourceProsBoard-GetRequirementActivity',      
 --'SourceProsBoard-GetOffboardingStage',      
 --'SourceProsBoard-GetQualifyingStage',      
 --'SourceProsBoard-SourceProsBoard',      
 --'SourceProsBoard-OnboardingExport',      
 --'SourceProsBoard-HiredExport',      
 --'SourceProsBoard-NegativeStartExport',      
 --'SourceProsBoard-ActiveHeadCountExport'      
 --   );        
 --  END        
        
        
        
        
   select isnull((SELECT          
    ControllerName as '@Name'        
    ,isnull((SELECT          
     ActionName         
    FROM #Permit AN        
    WHERE AN.ControllerName=PT.ControllerName             
    FOR XML PATH(''), TYPE        
    ),'')        
        
        
    FROM #Permit PT        
     --WHERE PT.WebArea=P2.WebArea        
    group by ControllerName        
    FOR XML PATH('Controller'), TYPE        
    ),'') --as 'controllers'        
   --),'')         
  FOR XML PATH('MenuPermissison')        
  drop table #Permit        
           
 END TRY               
 BEGIN CATCH        
  EXEC dbo.uspErrorHandling         
 END CATCH;        
END

GO

