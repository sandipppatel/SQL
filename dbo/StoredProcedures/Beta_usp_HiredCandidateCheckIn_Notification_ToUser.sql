CREATE PROCEDURE [Beta_usp_HiredCandidateCheckIn_Notification_ToUser]   
/*    
Author  : Shailesh Desai    
Created On : 07/01/2020    
Description : Notification Details for Hired Candidate Check In to User...............    
Parameters : EXEC  [dbo].[Beta_usp_HiredCandidateCheckIn_Notification_ToUser] 584266,0,1  
-- =============================================    
-- Change History     
-- No  Date   Author    Desc    
-- 1  22 Apr 2025  Vaibhavi Raval  Replace SP-ATS URL -> TA-ATS URL  
-- 2  15 July 2025 Sandip Patel. - add ISNULL function in Subject and Body making. 
-- =============================================    
*/    
    
@CandidateID INT     = 0,    
@Type        BIT     = 0,  --0 = CheckIn, 1 = Not Reach    
@CompanyID   TINYINT = 0,    
@OfferAccepetedID INT=0    
AS    
     BEGIN    
         BEGIN TRY        
             SET NOCOUNT ON;    
    IF NOT Exists(select 1 from ConsultantCheckInTxn WITH(NOLOCK) WHERe OfferAccepetedID=@OfferAccepetedID    
     AND CandidateID=@CandidateID)    
     BEGIN    
     INSERT INTO ConsultantCheckInTxn(OfferAccepetedID,CandidateID,IsNotCheckIn,CreatedDate)    
     VALUES(@OfferAccepetedID,@CandidateID,@Type,GETDATE())    
        
     DECLARE @EmailBody VARCHAR(MAX)= NULL;    
     DECLARE @FromEmailID INT= 0;    
     DECLARE @CurrentUserEmail VARCHAR(255)= NULL;    
     DECLARE @CurrentUserName VARCHAR(50)= '';    
     SELECT @FromEmailID = FM.FromEmailID,    
      @CurrentUserEmail = FM.Email,    
      @CurrentUserName = UM.DisplayUserName    
     FROM UserMaster UM WITH (NOLOCK)    
     INNER JOIN UserCompanyTxn uTxn WITH (NOLOCK)     
      ON uTxn.UserID = UM.UserID AND UTxn.ClientAccountTypeID = 1    
     INNER JOIN FromEmailMaster FM WITH (NOLOCK) ON FM.FromEmailID=uTxn.FromEmailID    
      AND FM.IsActive = 1    
      AND FM.ClientAccountTypeID = 1    
     WHERE um.UserID = 55    
      AND UM.CompanyID = @CompanyID;    
                 
      DECLARE @CandidateName VARCHAR(250)= NULL;    
      DECLARE @JobCode VARCHAR(250)= NULL;    
      DECLARE @ClientName VARCHAR(150)= NULL;    
      DECLARE @Subject VARCHAR(250)= NULL;    
      DECLARE @EmailTo VARCHAR(1000)= NULL;    
      DECLARE @EmailCC VARCHAR(1000)= NULL;    
      DECLARE @SourceProsUrl VARCHAR(500)= NULL;    
      DECLARE @RequirementID INT= 0;    
               
      SELECT @EmailCC = KeyValue    
      FROM AppConfig    
      WHERE KeyText = 'Internal.ConsultantCheckInEmail'    
         AND CompanyID = @CompanyID;    
               
      --SELECT @SourceProsUrl = KeyValue    
      --FROM AppConfig    
      --WHERE CompanyID = 1    
      --   AND KeyText = 'SiteURL';    
        
   SELECT @SourceProsUrl = KeyValue      
     FROM AppConfig      
    WHERE CompanyID = 1 AND KeyText = 'TalentArbor.SiteURL';  
  
      DECLARE @EID INT= 0;    
         
      SELECT TOP 1 @CandidateName =ISNULL( NULLIF(CONCAT(CM.FirstName, ' ', NULLIF(CONCAT(CM.LastName, ' '), ' ')), ''),'--'),    
                          @ClientName = ISNULL(CL.ClientName,'--'),    
                          @RequirementID = RM.RequirementID,    
                          @JobCode = ISNULL(RM.RequirementCode,'--'),    
                          @EmailTo = CONCAT(ISNULL(UMAM.UserEmail,''), ';', ISNULL(UMTL.UserEmail,''), ';', ISNULL(UMSDM.UserEmail, ''), ';', ISNULL(BDMUM.UserEmail, ''))    
      FROM OfferAcceptedMaster OAM WITH (NOLOCK)    
      INNER JOIN OfferAcceptedTXN oTxn WITH (NOLOCK) ON oTxn.OfferAcceptedID = oam.OfferAcceptedID    
      INNER JOIN MultipleSelection MS WITH (NOLOCK) ON MS.MultipleSelectionID = oTxn.MultipleSelectionID    
                    AND MS.ActionTaken = 7    
      INNER JOIN Selection SS WITH (NOLOCK) ON SS.SelectionID = MS.SelectionID    
      INNER JOIN CandidateMaster CM WITH (NOLOCK) ON CM.CandidateID = SS.CandidateID    
      INNER JOIN RequirementMaster RM WITH (NOLOCK) ON SS.RequirementID = RM.RequirementID    
      LEFT JOIN RequirementUserTxn RUT WITH (NOLOCK) ON RUT.RequirementID = RM.RequirementID    
      LEFT JOIN UserMaster UMAM WITH (NOLOCK) ON UMAM.UserID = RUT.AccountManager    
      LEFT JOIN UserMaster UMTL WITH (NOLOCK) ON UMTL.UserID = RUT.TeamLead    
      LEFT JOIN UserMaster UMSDM WITH (NOLOCK) ON UMSDM.UserID = RUT.SDMID    
      INNER JOIN ClientMaster CL WITH (NOLOCK) ON CL.ClientID = RM.ClientID    
      LEFT JOIN RequirementBusinessDevelopmentManagerUserTxn RBDM WITH (NOLOCK) ON RBDM.RequirementID = RM.RequirementID    
      LEFT JOIN UserMaster BDMUM WITH (NOLOCK) ON BDMUM.UserID = RBDM.BDMUserID    
      WHERE oam.HiringStatusID = 2    
      AND CM.CandidateID = @CandidateID  AND OAM.OfferAcceptedID=@OfferAccepetedID;    
          
      IF(@Type = 0) --Check In    
        BEGIN    
         SELECT @EmailBody = ViewContent    
         FROM ViewMaster WITH (NOLOCK)    
         WHERE ViewPath = '/Views/MailTemplate/InternalConsultantCheckInEmail.cshtml'    
            AND CompanyID = @CompanyID;    
         IF(@EmailBody IS NOT NULL)    
          BEGIN    
           DECLARE @EmailText VARCHAR(MAX);    
           SET @EmailText = @EmailBody;    
           SET @Subject = ISNULL(@CandidateName, '')+' Check-In confirmation at '+ ISNULL(@ClientName, '') +' location';    
           SET @EmailText = REPLACE(@EmailText, '#CandidateURL#', @SourceProsUrl+'TalentManagement/Candidate/Details/'+LTRIM(RTRIM(STR(@CandidateID))));    
           SET @EmailText = REPLACE(@EmailText, '#RequirementURL#', @SourceProsUrl+'TalentManagement/Requirement/Details/'+LTRIM(RTRIM(STR(@RequirementID))));    
           SET @EmailText = REPLACE(@EmailText, '#CandidateName#', ISNULL(@CandidateName, ''));    
           SET @EmailText = REPLACE(@EmailText, '#ClientName#', ISNULL(@ClientName, ''));    
           SET @EmailText = REPLACE(@EmailText, '#Time#', CONVERT(VARCHAR, CAST(GETDATE() AS DATETIME), 100));    
           SET @EmailText = REPLACE(@EmailText, '#JobCode#', ISNULL(@JobCode,''));    
           EXEC Beta_usp_IU_EmailNotificationToUser    
             @EmailTo,    
             @EmailCC,    
             @CurrentUserEmail,    
             @Subject,    
             @EmailText,    
             @FromEmailID,    
             55,    
             @CompanyID,    
             @EID OUTPUT;    
                
            IF(@EID > 0)    
             BEGIN    
              EXEC Beta_usp_HiredCandidateCheckIn_Notification_ToCandidate    
                @CandidateID,    
                @CompanyID,    
                @OfferAccepetedID;    
             END;    
          END;    
       END;    
      ELSE    
       BEGIN    
         SELECT @EmailBody = ViewContent    
         FROM ViewMaster WITH (NOLOCK)    
         WHERE ViewPath = '/Views/MailTemplate/InternalConsultantNotCheckEmail.cshtml'    
            AND CompanyID = @CompanyID;    
         --SELECT @EmailTo = KeyValue    
         --FROM AppConfig    
         --WHERE KeyText = 'Internal.ConsultantCheckInEmail'    
         --      AND CompanyID = @CompanyID;    
         IF(@EmailBody IS NOT NULL)    
          BEGIN    
           SET @EmailText = @EmailBody;    
           SET @Subject = ISNULL(@CandidateName, '')+' NOT Check-In to '+ISNULL(@ClientName, '')+' location';    
           SET @EmailText = REPLACE(@EmailText, '#CandidateURL#', @SourceProsUrl+'TalentManagement/Candidate/Details/'+LTRIM(RTRIM(STR(@CandidateID))));    
           SET @EmailText = REPLACE(@EmailText, '#RequirementURL#', @SourceProsUrl+'TalentManagement/Requirement/Details/'+LTRIM(RTRIM(STR(@RequirementID))));    
           SET @EmailText = REPLACE(@EmailText, '#CandidateName#', ISNULL(@CandidateName, ''));    
           SET @EmailText = REPLACE(@EmailText, '#ClientName#', ISNULL(@ClientName, ''));    
           SET @EmailText = REPLACE(@EmailText, '#Time#', CONVERT(VARCHAR, CAST(GETDATE() AS DATETIME), 100));    
           SET @EmailText = REPLACE(@EmailText, '#JobCode#', ISNULL(@JobCode,''));    
           EXEC Beta_usp_IU_EmailNotificationToUser    
             @EmailTo,    
             @EmailCC,    
             @CurrentUserEmail,    
             @Subject,    
             @EmailText,    
             @FromEmailID,    
             55,    
             @CompanyID,    
             @EID OUTPUT;              END;    
       END;    
    END    
       
    SET NOCOUNT OFF;    
         END TRY    
         BEGIN CATCH    
             EXEC uspErrorHandling;    
         END CATCH;    
     END;

GO

