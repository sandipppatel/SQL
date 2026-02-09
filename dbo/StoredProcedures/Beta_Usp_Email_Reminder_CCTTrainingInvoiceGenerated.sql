
CREATE PROCEDURE [Beta_Usp_Email_Reminder_CCTTrainingInvoiceGenerated] 
-- =============================================  
-- Author:  Sweta Rana  
-- Create date: 26-8-2020  
-- Description: Send email Account Team,AccountManger,Recruiter  
---    EXEC [Beta_Usp_Email_Reminder_CCTTrainingInvoiceGenerated] 1242303,1  
-- =============================================  
-- Change History   
-- No		Date			Author				Desc  
-- 1		22 Apr 2025		Vaibhavi Raval		Replace SP-ATS URL -> TA-ATS URL
-- =============================================  
@CandidateID INT = 0,  
@CompanyID TINYINT = 0  
AS  
     BEGIN  
         -- SET NOCOUNT ON added to prevent extra result sets from  
         -- interfering with SELECT statements.  
         SET NOCOUNT ON;  
         BEGIN TRY  
             DECLARE @CandidateName VARCHAR(200)= '';  
             DECLARE @ClientName VARCHAR(200)= '';  
             DECLARE @ClientID INT= 0;  
             DECLARE @RequirementCode VARCHAR(200)= '';  
             DECLARE @RequirementID INT= 0;  
             DECLARE @EmailBody VARCHAR(MAX)= '';  
             DECLARE @EmailTo VARCHAR(1000)= '';  
             DECLARE @EmailCC VARCHAR(1000)= '';  
             DECLARE @EmailBCC VARCHAR(1000)= '';  
             DECLARE @EmailSubject VARCHAR(1000)= '';  
             DECLARE @AMEmail VARCHAR(1000)= '';  
             DECLARE @TLEmail VARCHAR(1000)= '';  
             DECLARE @FromEmailID VARCHAR(1000)= '';  
             DECLARE @UserID INT= 0;  
             DECLARE @SiteURL VARCHAR(2000);  
             DECLARE @ID INT= 0;  
			 DECLARE @SourceProsUrl VARCHAR(500)= NULL; 
             SELECT @FromEmailID = FM.FromEmailID,  
                    @UserID = UM.UserID  
             FROM UserMaster UM WITH (NOLOCK)  
                  INNER JOIN FromEmailMaster FM WITH (NOLOCK) ON FM.UserID = UM.UserID  
                                                                 AND FM.IsActive = 1 --commented for test and dev  
                                                                 AND FM.ClientAccountTypeID = 1  
             WHERE FM.UserID = 55  
                   AND UM.CompanyID = 1;  
             SET @SiteURL =  
             (  
                 SELECT KeyValue  
                 FROM AppConfig WITH (NOLOCK)  
                 WHERE CompanyID = @CompanyID  
                       AND KeyText = 'SiteURL'  
             );  
			 SELECT @SourceProsUrl = KeyValue    
				 FROM AppConfig    
				WHERE CompanyID = 1 AND KeyText = 'TalentArbor.SiteURL';
             SELECT DISTINCT  
                    @CandidateID = CM.CandidateID,  
                    @CandidateName = ISNULL(Cm.CandidateName,''),  
                    @AMEmail = ACname.UserEmail,  
                    @TLEmail = TeamLead.UserEmail,  
                    @ClientName = ISNULL(Client.ClientName, ''),  
                    @RequirementCode = ISNULL(RM.RequirementCode, ''),  
                    @RequirementID = RM.RequirementID,  
                    @ClientID = Client.ClientID  
             FROM Employment E WITH (NOLOCK)  
                  LEFT JOIN EmploymentOfferAcceptedTXN EOATXN WITH (NOLOCK) ON E.EmploymentOATXNID = EOATXN.EmploymentOATXNID  
                  LEFT JOIN OfferAcceptedTXN OATXN WITH (NOLOCK) ON EOATXN.OfferAcceptedTXNID = OATXN.OfferAcceptedTXNID  
                  LEFT JOIN OfferAcceptedMaster OAM WITH (NOLOCK) ON OATXN.OfferAcceptedID = OAM.OfferAcceptedID  
                  LEFT JOIN MultipleSelection MS WITH (NOLOCK) ON OATXN.MultipleSelectionID = MS.MultipleSelectionID  
                  LEFT JOIN Selection S WITH (NOLOCK) ON MS.SelectionID = S.SelectionID  
                  INNER JOIN vw_CandidateBasicDetail CM WITH (NOLOCK) ON S.CandidateID = CM.CandidateID  
                  INNER JOIN RequirementMaster RM WITH (NOLOCK) ON S.RequirementID = RM.RequirementID  
                  LEFT OUTER JOIN RequirementUserTxn rut WITH (NOLOCK) ON rm.RequirementID = rut.RequirementID  
                  LEFT OUTER JOIN UserMaster ACname WITH (NOLOCK) ON ACname.UserID = RUT.AccountManager  
                  LEFT OUTER JOIN UserMaster TeamLead WITH (NOLOCK) ON RUT.TeamLead = TeamLead.UserID  
                  INNER JOIN ClientMaster Client WITH (NOLOCK) ON RM.ClientID = Client.ClientID  
             WHERE E.CompanyID = @CompanyID  
                   AND OAM.IsCCTTraining = 1 --commented for test and dev  
                   AND S.CandidateID = @CandidateID;  
             SET @EmailSubject = 'CCT Training Invoice Generated for '+' '+@CandidateName;  
             SET @EmailCC = 'accounting@rangam.com';  
             SET @EmailTo = @AMEmail+';'+@TLEmail;  
             SET @EmailBody =  
             (  
                 SELECT ViewContent  
                 FROM ViewMaster WITH (NOLOCK)  
                 WHERE ViewPath = '/Views/MailTemplate/InternalCCTTrainingInvoiceGeneratedEmail.cshtml'  
                       AND CompanyID = @CompanyID  
             );  
             IF(@EmailBody <> '')  
                 BEGIN  
                     SET @EmailBody = REPLACE(@EmailBody, '#CandidateName#', ISNULL(@CandidateName, ''));  
                     SET @EmailBody = REPLACE(@EmailBody, '#JobCode#', ISNULL(@RequirementCode, ''));  
                     SET @EmailBody = REPLACE(@EmailBody, '#ClientName#', ISNULL(@ClientName, ''));  
                     SET @EmailBody = REPLACE(@EmailBody, '#CandidateURL#', @SourceProsUrl+'TalentManagement/Candidate/Details/'+LTRIM(RTRIM(STR(@CandidateID))));  
                     SET @EmailBody = REPLACE(@EmailBody, '#RequirementURL#', @SourceProsUrl+'TalentManagement/Requirement/Details/'+LTRIM(RTRIM(STR(@RequirementID))));  
                 END;  
             EXEC Beta_usp_IU_EmailNotificationToUser  
                  @EmailTo,  
                  NULL,  
                  @EmailCC,  
                  @EmailSubject,  
                  @EmailBody,  
                  @FromEmailID,  
                  @UserID,  
                  @CompanyID,  
                  @ID OUTPUT;  
             SELECT @ID;  
         END TRY  
        BEGIN CATCH  
  EXEC uspErrorHandling  
 END CATCH;  
         SET NOCOUNT OFF;  
     END;

GO

