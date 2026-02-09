

CREATE PROCEDURE [dbo].[Beta_Usp_Career_SendRecoverPasswordEmail]  
-- =============================================  
-- Author:  Vaibhavi Raval  
-- Create date: 27th May 2019  
-- Description: Send email on RecoverPassword for career site by PIN  
-- =============================================  
-- Add the parameters for the stored procedure here  
/* Update History  
Sr.       UpdatedOn            UpdatedBy                   Desc  
1.        03 April 2025    Srishti Gaur        Replace Carrer URL to TA   
*/  
@EmailTo       VARCHAR(255) = NULL,  
@Code          VARCHAR(500) = NULL,  
@CreatePassUrl VARCHAR(500) = NULL  
AS  
     BEGIN  
         -- SET NOCOUNT ON added to prevent extra result sets from  
         -- interfering with SELECT statements.  
         SET NOCOUNT ON;  
         -- Insert statements for procedure here  
         BEGIN TRY  
             DECLARE @EmailTemplateID INT= 92, @WebUrl VARCHAR(250)= NULL;  
             SELECT TOP 1 @WebUrl = KeyValue  
             FROM AppConfig  
             WHERE CompanyID = 1  
                   AND KeyText = 'TalentArbor.SiteUrl';  
             DECLARE @EmailToCandidateID INT= 0, @CandidateID INT= 0, @RandEmailCode INT= 0, @EmailBody NVARCHAR(MAX)= '', @CandidateName VARCHAR(100)= '';  
             IF EXISTS  
             (  
                 SELECT 1  
                 FROM CandidateMaster WITH (NOLOCK)  
                 WHERE Email = @EmailTo  
             )  
                 BEGIN  
                     SELECT TOP 1 @CandidateID = CandidateID,  
                                  @CandidateName = ISNULL(CandidateName, '')  
                     FROM dbo.Beta_vw_Candidate_All_Detail WITH (NOLOCK)  
                     WHERE Email = @EmailTo;  
                     BEGIN TRAN;  
                     SELECT @EmailBody = TemplateFile  
                     FROM TemplateMaster WITH (NOLOCK)  
                     WHERE TemplateID = @EmailTemplateID;  
                     SET @EmailBody = REPLACE(REPLACE(REPLACE(@EmailBody, '#Receivername#', @CandidateName), '#PasswordUrl#', CONCAT(@WebUrl, @CreatePassUrl)), '#Code#', @Code);  
                     --IF NOT EXISTS  
                     --(  
                     --    SELECT 1  
                     --    FROM SendCodeExpiry WITH (NOLOCK)  
                     --    WHERE CandidateID = @CandidateID  
                     --)  
                     --    BEGIN  
                     --        IF NOT EXISTS  
                     --        (  
                     --            SELECT 1  
                     --            FROM SendCodeExpiry WITH (NOLOCK)  
                     --            WHERE CandidateID = @CandidateID  
                     --        )  
                     --            BEGIN  
                     --                INSERT INTO SendCodeExpiry  
                     --                VALUES  
                     --                (@CandidateID,  
                     --                 GETDATE(),  
                     --                 0  
                     --                );  
                     --            END;     
     IF EXISTS  
                     (  
                         SELECT 1  
                         FROM SendCodeExpiry WITH (NOLOCK)  
                         WHERE CandidateID = @CandidateID AND IsSent = 0 --AND SentDateTime >= GETDATE()  
                     )  
                         BEGIN  
                             UPDATE SendCodeExpiry  
                               SET  
                                   IsSent = 1  
                             WHERE CandidateID = @CandidateID;  
                         END;                    
                     IF NOT EXISTS  
                     (  
                         SELECT 1  
                         FROM SendCodeExpiry WITH (NOLOCK)  
                         WHERE CandidateID = @CandidateID AND IsSent = 0  
                     )                        
                         BEGIN  
                             INSERT INTO SendCodeExpiry(CandidateID,SentDateTime,IsSent,Code)  
                             VALUES  
                             (@CandidateID,  
                              GETDATE(),  
                              0,  
      @Code  
                             );  
                             INSERT INTO dbo.EmailToCandidate  
                             (FromEmailID,  
                              EmailTo,  
                              EmailSubject,  
                              EmailBody,  
                              EmailSentDate,  
                              EmailSentTypeID,  
                              RequirementID,  
                              UserID,  
                              CompanyID  
                             )  
                             VALUES  
                             (1,  
                              @EmailTo,  
                             (  
                                 SELECT TOP 1 TemplateTitle  
                                 FROM TemplateMaster WITH (NOLOCK)  
                                 WHERE TemplateID = @EmailTemplateID  
                             ),  
                              @EmailBody,  
                              GETDATE(),  
                              2,  
                              NULL,  
                              1,  
                              1  
                             );  
                             SET @EmailToCandidateID = IDENT_CURRENT('EmailToCandidate');  
                             IF @EmailToCandidateID > 0  
                                AND EXISTS  
                             (  
                                 SELECT 1  
                                 FROM CandidateMaster WITH (NOLOCK)  
                                 WHERE Email = @EmailTo  
                             )  
                                 BEGIN  
                                     INSERT INTO dbo.EmailToCandidateTxn  
                                     (EmailToCandidateID,  
                                      CandidateID  
                                     )  
                                     VALUES  
                                     (@EmailToCandidateID,  
                                      @CandidateID  
                                     );  
                                     EXEC Beta_usp_IU_Replica_EmailToCandidate  
                                          @EmailToCandidateID;  
                                 END;  
                             SELECT 1 AS 'Result';  
                         END;                       
                     --IF EXISTS  
                     --(  
                     --    SELECT 1  
                     --    FROM SendCodeExpiry WITH (NOLOCK)  
                     --    WHERE CandidateID = @CandidateID  
                     --)  
                     --    BEGIN  
                     --        IF @@TRANCOUNT > 0  
                     --            BEGIN  
                     --                UPDATE SendCodeExpiry  
                     --                  SET  
                     --                      IsSent = 0  
                     --                WHERE CandidateID = @CandidateID;  
                     --            END;  
                     --        ELSE  
                     --            BEGIN  
                     --                UPDATE SendCodeExpiry  
                     --                  SET  
                     --                      IsSent = 1  
                     --                WHERE CandidateID = @CandidateID;  
                     --            END;  
                     --    END;  
                     --SELECT 1 AS 'Result';  
                     --    END;  
                     --ELSE  
                     --    BEGIN  
                     --        SELECT-1 AS 'Result';  
                     --    END;  
     IF EXISTS  
                     (  
                         SELECT 1  
                         FROM SendCodeExpiry WITH (NOLOCK)  
                         WHERE CandidateID = @CandidateID AND IsSent = 0  AND SentDateTime < GETDATE()  
                     )  
                         BEGIN                               
                             SELECT SentDateTime AS 'Result'  
                           FROM SendCodeExpiry WITH (NOLOCK)  
                             WHERE CandidateID = @CandidateID AND IsSent = 0  AND SentDateTime < GETDATE() order by SendCodeID desc;  
                         END;    
                     COMMIT TRAN;  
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

