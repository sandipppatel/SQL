CREATE PROCEDURE [dbo].[Beta_usp_HiredCandidateCheckIn_Notification_ToCandidate] 
  
/*  
Author  : Sweta Rana  
Created On : 20-10-2020  
Description : Notification Details for Hired Candidate Check In to Candidate with UserName and Password...............  
Parameters : EXEC  [dbo].[Beta_usp_HiredCandidateCheckIn_Notification_ToCandidate] 584266,1  
-- =============================================  
-- Change History   
-- No		Date			Author				Desc  
-- 1		22 Apr 2025		Vaibhavi Raval		Replace SP-ATS URL -> TA-ATS URL
-- =============================================  
*/  
  
@CandidateID INT     = 0,  
@CompanyID   TINYINT = 0,  
@OfferAccepetedID INT=0  
AS  
     BEGIN  
         BEGIN TRY  
             SET NOCOUNT ON;  
             DECLARE @EmailBody NVARCHAR(MAX)= NULL;  
             DECLARE @FromEmailID INT= 0;  
             DECLARE @CurrentUserEmail VARCHAR(255)= NULL;  
             DECLARE @CurrentUserName VARCHAR(50)= '';  
             DECLARE @Ext VARCHAR(5)= NULL;  
             DECLARE @UserWorkPhone VARCHAR(20)= NULL;  
             DECLARE @UserID INT= 0;  
             DECLARE @CandidateName VARCHAR(250)= NULL;  
             DECLARE @JobCode VARCHAR(250)= NULL;  
             DECLARE @ClientName VARCHAR(150)= NULL;  
             DECLARE @Subject VARCHAR(250)= NULL;  
             DECLARE @EmailTo VARCHAR(1000)= NULL;  
             DECLARE @EmailCC VARCHAR(1000)= NULL;  
             DECLARE @SourceProsUrl VARCHAR(500)= NULL;  
             DECLARE @RequirementID INT= 0;  
             DECLARE @AMEmail VARCHAR(255)= '';  
             DECLARE @SDMEmail VARCHAR(255)= '';  
             DECLARE @UserName VARCHAR(255)= '';  
             DECLARE @Password VARCHAR(255)= '';  
             DECLARE @IsLoginCreated BIT= 0;  
    
  
  
             --SELECT @EmailCC = KeyValue From AppConfig WHERE KeyText = 'Internal.ConsultantCheckInEmail' AND CompanyID = @CompanyID   
             --SELECT @SourceProsUrl = KeyValue  
             --FROM AppConfig  
             --WHERE CompanyID = 1  
             --      AND KeyText = 'SiteURL';   
			 SELECT @SourceProsUrl = KeyValue    
				 FROM AppConfig    
				WHERE CompanyID = 1 AND KeyText = 'TalentArbor.SiteURL';
             --DECLARE @EID INT=0  
  
             SELECT  @CandidateName = NULLIF(CONCAT(CM.FirstName, ' ', NULLIF(CONCAT(CM.LastName, ' '), ' ')), ''),  
                          @ClientName = CL.ClientName,  
                          @RequirementID = RM.RequirementID,  
                          @JobCode = RM.RequirementCode,  
                          @EmailTo = ISNULL(CM.Email, ''),  
                          @AMEmail = ISNULL(ACname.UserEmail, ''),  
                          @SDMEmail = ISNULL(SDMname.UserEmail, ''),  
                          @UserName = ISNULL(HCCL.UserName, ''),  
                          @Password = ISNULL(HCCL.PassWord, ''),  
                          @IsLoginCreated = ISNULL(HCCL.IsLoginCreated, 0),  
                          --@EmailCC = ISNULL(@AMEmail, '')+';'+ISNULL(@SDMEmail, ''),  
                          @FromEmailID = FM.FromEmailID,  
                          @CurrentUserEmail = FM.Email,  
                          @CurrentUserName = UM.DisplayUserName,  
                          @Ext = UM.Extension,  
                          @UserID = MS.UserID  
             FROM  OfferAcceptedMaster OAM WITH (NOLOCK)   
                  LEFT JOIN OfferAcceptedTXN OAT WITH (NOLOCK) ON OAM.OfferAcceptedID = OAT.OfferAcceptedID  
      LEFT JOIN EmploymentOfferAcceptedTXN EOAT WITH (NOLOCK) ON EOAT.OfferAcceptedTXNID = OAT.OfferAcceptedTXNID  
      LEFT JOIN HiredCandidateCHKList HCCL WITH (NOLOCK) ON HCCL.EmploymentOATXNID = EOAT.EmploymentOATXNID  
                  LEFT JOIN MultipleSelection MS WITH (NOLOCK) ON OAT.MultipleSelectionID = MS.MultipleSelectionID  
                  LEFT JOIN Selection S WITH (NOLOCK) ON MS.SelectionID = S.SelectionID  
                  LEFT JOIN CandidateMaster CM WITH (NOLOCK) ON S.CandidateID = CM.CandidateID  
                  LEFT JOIN RequirementMaster RM WITH (NOLOCK) ON S.RequirementID = RM.RequirementID  
                  LEFT JOIN RequirementUserTxn RUT WITH (NOLOCK) ON RM.RequirementID = RUT.RequirementID  
                  LEFT JOIN ClientMaster CL WITH (NOLOCK) ON RM.ClientID = CL.ClientID  
                  LEFT JOIN UserMaster ACname WITH (NOLOCK) ON RUT.AccountManager = ACname.UserID  
                  LEFT JOIN UserMaster SDMname WITH (NOLOCK) ON RUT.SDMID = SDMname.UserID  
                  LEFT JOIN UserMaster UM WITH (NOLOCK) ON UM.UserID = MS.UserID  
      LEFT JOIN UserCompanyTXn uTxn WITH (NOLOCK) ON uTxn.UserID = UM.UserID  
                  LEFT JOIN FromEmailMaster FM WITH (NOLOCK) ON FM.FromEmailID = uTxn.FromEmailID  
             WHERE CM.CandidateID = @CandidateID AND OAM.OfferAcceptedID=@OfferAccepetedID   
  
             IF(@IsLoginCreated = 1)  
                 BEGIN  
                     PRINT('1');  
                     SELECT @EmailBody = ViewContent  
                     FROM ViewMaster WITH (NOLOCK)  
                     WHERE ViewPath = '/Views/MailTemplate/OnBoardingCheckInConfirmationEmailToCandidate.cshtml'  
                           AND CompanyID = @CompanyID;  
                     IF(@EmailBody IS NOT NULL)  
                         BEGIN  
                             DECLARE @EmailText NVARCHAR(MAX);  
                             SET @EmailText = @EmailBody;  
                             SET @Subject = 'Check-In confirmation at '+@ClientName+' location';  
                             --SET @EmailText = REPLACE(@EmailText, '#CandidateName#', @CandidateName);  
                             SET @EmailText = REPLACE(@EmailText, '#RequirementURL#', @SourceProsUrl+'TalentManagement/Requirement/Details/'+LTRIM(RTRIM(STR(@RequirementID))));  
                             SET @EmailText = REPLACE(@EmailText, '#CandidateName#', ISNULL(@CandidateName, ''));  
                             SET @EmailText = REPLACE(@EmailText, '#ClientName#', ISNULL(@ClientName, ''));  
                             --SET @EmailText=REPLACE(@EmailText,'#Time#',CONVERT(varchar,CAST(GETDATE() AS DATETIME),100))  
                             SET @EmailText = REPLACE(@EmailText, '#JobCode#', @JobCode);  
                             SET @EmailText = REPLACE(@EmailText, '#CheckInUserName#', @UserName);  
                             SET @EmailText = REPLACE(@EmailText, '#CheckInPassword#', @Password);  
                             SET @EmailText = REPLACE(@EmailText, '#ExtNo#', 'Ext:'+ISNULL(@Ext, ''));  
                             SET @EmailText = REPLACE(@EmailText, '#UserEmail#', ISNULL(@CurrentUserEmail, ''));  
                             SET @EmailText = REPLACE(@EmailText, '#UserName#', ISNULL(@CurrentUserName, ''));  
                             SET @EmailText = REPLACE(@EmailText, '#UserDirectPhone#',  
                                                                  CASE  
                                                                      WHEN @UserWorkPhone IS NOT NULL  
                                                                           AND @UserWorkPhone <> '908-704-8843'  
                                                                      THEN '<b>Direct Phone :</b>'+@UserWorkPhone  
                                                                      ELSE ''  
                                                                  END);  
       PRINT(@EmailText)  
                             EXEC [dbo].[Beta_usp_IU_EmailToCandidate]  
                                  @FromEmailID = @FromEmailID,  
                                  @EmailTo = @EmailTo,  
                                  @EmailSubject = @Subject,  
                                  @EmailBody = @EmailText,  
                                  @EmailSentTypeID = 6,  
                                  @CandidateID = @CandidateID,  
                                  @RequirementID = 0,  
                                  @UserID = @UserID,  
                                  @EmailReceiveFromSvcID = 0,  
                                  @EmailStatusID = 0,  
                                  @IsInstantMail = 0,  
                                  @CompanyID = @CompanyID;  
                         END;  
                 END;  
               
             SET NOCOUNT OFF;  
         END TRY  
         BEGIN CATCH  
             EXEC uspErrorHandling;  
         END CATCH;  
     END;

GO

