
  
CREATE PROCEDURE [dbo].[Beta_Usp_Email_Reminder_JobAlertVerification]  
-- =============================================  
-- Author:  Apeksha Patel  
-- Create date: 19-May-2020  
-- Description: Send email to wihtout login/unregisterd candidate for Reminder: verification of job alert  
---    EXEC [Beta_Usp_Email_Reminder_JobAlertVerification]  
--Change History  
--Sr,No         Name               Date              CAB ID/Reason                       Changes   
-- 1)         Sandip Patel       10 july 2023         Production Issue                 Surpassed the While Loop   
--2)   Srishti Gaur  03-Apr-2025   Replace Carrer URL to TA   
-- =============================================  
  
AS  
     BEGIN  
         -- SET NOCOUNT ON added to prevent extra result sets from  
         -- interfering with SELECT statements.  
         SET NOCOUNT ON;  
  
         -- Insert statements for procedure here  
         BEGIN TRY  
             IF OBJECT_ID('tmpdb..#TempCandlist') IS NOT NULL  
                 BEGIN  
                     DROP TABLE #TempCandlist;  
                 END;  
             SELECT JAM.JobAlertMasterID,  
                    JAM.Email,  
                    ROW_NUMBER() OVER(ORDER BY JAM.JobAlertMasterID) SrNo  
             INTO #TempCandlist  
             FROM JobAlertMaster JAM WITH (NOLOCK)  
             WHERE JAM.IsAlertActive = 0  
                   AND JAM.IsCandidateWithoutLogin = 1  
       AND (DATEPART(DAY,GETDATE()) - DATEPART(DAY, JAM.CreatedDate)) in (3, 6);  
  
             DECLARE @EmailTemplateID INT= 98;  
             DECLARE @EmailToCandidateID INT= 0, @EmailBody NVARCHAR(MAX)= '', @RangamCareerSiteUrl VARCHAR(500);  
             SELECT @RangamCareerSiteUrl = KeyValue  
             FROM AppConfig  
             WHERE CompanyID = 1  
                   AND KeyText = 'TalentArbor.SiteUrl';  
             DECLARE @min INT= 1, @max INT= 0;  
             SELECT @max = MAX(SrNo)  
             FROM #TempCandlist WITH (nolock);  
  
             WHILE @min <= 0  
                 BEGIN  
                     DECLARE @JobAlertID INT= 0, @Email VARCHAR(250)= '';  
                     SELECT @Email = JM.Email,  
                            @JobAlertID = JM.JobAlertMasterID  
                     FROM JobAlertMaster JM WITH (nolock)  
                          INNER JOIN #TempCandlist TC WITH (nolock) ON TC.JobAlertMasterID = JM.JobAlertMasterID  
                     WHERE TC.SrNo = @min;  
                     IF(@JobAlertID <> 0  
                        AND @JobAlertID IS NOT NULL  
                        AND @Email IS NOT NULL  
                        AND @Email != '')  
                         BEGIN  
                             BEGIN TRAN;  
                             SELECT @EmailBody = TemplateFile  
                             FROM TemplateMaster WITH (NOLOCK)  
                             WHERE TemplateID = @EmailTemplateID;  
                             SET @EmailBody = REPLACE(@EmailBody, '#JobAlertVerificationURL#', @RangamCareerSiteUrl+'SupportProvider/JobAlert/IUAlert/'+LTRIM(RTRIM(STR(@JobAlertID))));  
                             --SET @EmailBody = REPLACE(@EmailBody, '#CandidateUrl#', @SourceProsUrl+'/Candidate/Details/'+ ltrim(rtrim(str(@candidateID))));  
                             --SET @EmailBody = REPLACE(@EmailBody, '#RequirementCode#', ISNULL(@RequirementCode,''));  
                             --SET @EmailBody = REPLACE(@EmailBody, '#CandidateName#', ISNULL(@CandidateName,''));  
  
                             INSERT INTO [dbo].[EmailToCandidate]  
                             ([FromEmailID],  
                              [EmailTo],  
                              [EmailSubject],  
                              [EmailBody],  
                              [EmailSentDate],  
                              [EmailSentTypeID],  
                              [RequirementID],  
                              [UserID],  
                              [CompanyID]  
                             )  
 VALUES  
                             (1,  
                              @Email,  
                             (  
                                 SELECT TemplateTitle  
                                 FROM TemplateMaster WITH (NOLOCK)  
                                 WHERE TemplateID = @EmailTemplateID  
                             ),  
                              @EmailBody,  
                              GETDATE(),  
                              1,  
                              NULL,  
                              55,  
                              1  
                             );  
                             SET @EmailToCandidateID = IDENT_CURRENT('EmailToCandidate');  
                             IF(@EmailToCandidateID > 0)  
                                 BEGIN  
                                     EXEC Beta_usp_IU_Replica_EmailToCandidate  
                                          @EmailToCandidateID;  
                                 END;  
                             COMMIT TRAN;  
                             --SELECT @JobAlertID; --AS '@JobAlertID';  
                         END;  
                     SET @min = @min + 1;  
                 END;  
         END TRY  
         BEGIN CATCH  
             IF @@TRANCOUNT > 0  
                 ROLLBACK TRAN;  
             EXEC uspErrorHandling;  
             SELECT 0 AS 'Result';  
         END CATCH;  
         SET NOCOUNT OFF;  
     END;

GO

