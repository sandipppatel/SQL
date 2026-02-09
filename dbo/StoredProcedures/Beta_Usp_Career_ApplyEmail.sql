
  
CREATE PROCEDURE [dbo].[Beta_Usp_Career_ApplyEmail]      
-- =============================================      
-- Author:  Drashti Patel      
-- Create date: 25th March 2019      
-- Description: Send email on Apply Job for career site (with Register)      
-- EXEC [dbo].[Beta_Usp_Career_ApplyEmail]1242510,'drashtipatel@rangam.com',46055,11,55,1      
-- =============================================      
-- Add the parameters for the stored procedure here      
/*          
----------------------------------------------------------------------------------------------------          
Update History :-          
----------------------------------------------------------------------------------------------------          
SrNo.     UpdatedDate     UpdatedBy           Description          
1.        02 July 2024    Shailesh Desai      Adding Requirement User In Email Template CAB ID 10571      
2.        03 April 2025    Srishti Gaur        Replace Carrer URL to TA     
*/        
      
@CandidateID                  INT          = 0,      
@EmailTo                      VARCHAR(255) = NULL,      
@RequirementID                INT          = 0,      
@CompanyID                    INT          = 0,      
@AutoGenratedSourceProsUserId INT          = 0,      
@IsWithRegister               BIT          = 0      
      
--@CreatePassUrl VARCHAR(500) = NULL      
AS      
     BEGIN      
         SET NOCOUNT ON;      
         BEGIN TRY      
             DECLARE @EmailTemplateID INT= 0, @WebUrl VARCHAR(250)= NULL;      
             SELECT @WebUrl = URLName      
             FROM WebsiteURL WITH (NOLOCK)      
             WHERE URLID = 13;      
      
          
             DECLARE @CurrentUserEmail VARCHAR(255)= NULL;      
             DECLARE @CurrentUserName VARCHAR(50)= '';      
    Declare @RequirementTeameader INT = 0;      
      
    -- Set @EmailTo if it is NULL CABID:10625      
        IF @EmailTo IS NULL    
        BEGIN    
            SELECT @EmailTo = Email     
            FROM CandidateMaster WITH(NOLOCK)    
            WHERE CandidateId = @CandidateID;    
        END    
    
    
    SELECT @RequirementTeameader = RUT.TeamLead from RequirementUserTxn RUT WITH(NOLOCK) WHERE RUT.RequirementID = @RequirementID      
      
     SELECT @CurrentUserName=UM.DisplayUserName       
    ,@CurrentUserEmail=um.UserEmail      
    FROM UserMaster UM WITH(NOLOCK)      
     INNER JOIN UserCompanyTxn uct WITH(NOLOCK)      
      ON uct.UserID=um.UserID       
     INNER JOIN FromEmailMaster FM WITH(NOLOCK)      
      ON uct.FromEmailID=FM.FromEmailID AND FM.IsActive=1          
    WHERE UM.UserID = ISNULL(@RequirementTeameader,55)       
     AND uct.ClientAccountTypeID = 1       
     AND uct.CompanyID = @CompanyID      
      
      
             IF(@IsWithRegister = 1)      
                 BEGIN      
                     SET @EmailTemplateID = 78;      
                 END;      
             ELSE      
             IF(@IsWithRegister = 0)      
                 BEGIN      
                     SET @EmailTemplateID = 81;      
                 END;      
      
             DECLARE @EmailToCandidateID INT= 0, @EmailBody NVARCHAR(MAX)= '', @JobTitle VARCHAR(500)= NULL, @FirstName VARCHAR(100)= '';      
      
             IF(@CandidateID = 0)      
                 BEGIN      
                     SELECT TOP 1 @CandidateID = CandidateID,      
                                  @FirstName = FirstName      
                     FROM [dbo].[Beta_vw_Candidate_All_Detail] WITH (NOLOCK)      
                     WHERE Email = @EmailTo;      
                 END;      
             ELSE      
                 BEGIN      
                     SELECT TOP 1 @CandidateID = CandidateID,      
                                  @FirstName = FirstName      
                     FROM [dbo].[Beta_vw_Candidate_All_Detail] WITH (NOLOCK)      
                     WHERE CandidateID = @CandidateID;      
                 END;      
             IF(@RequirementID != 0)      
                 BEGIN      
        SELECT @JobTitle = JobTitleText      
                     FROM JobTitleMaster JTM WITH (NOLOCK)      
                          INNER JOIN RequirementMaster RM WITH (NOLOCK) ON RM.JobTitleID = JTM.JobTitleID      
                     WHERE RM.RequirementID = @RequirementID;      
                 END;      
         
   DECLARE @RangamCareerSiteUrl VARCHAR(500)      
   SELECT @RangamCareerSiteUrl = KeyValue      
             FROM AppConfig WITH (NOLOCK)      
             WHERE CompanyID = 1     
                   AND KeyText = 'TalentArbor.SiteUrl';      
      
   SET @RangamCareerSiteUrl = @RangamCareerSiteUrl+'job/details/'+LTRIM(STR(@RequirementID));      
            
             IF(@CandidateID != 0      
                AND @EmailTo IS NOT NULL      
                AND @EmailTo != '')      
                 BEGIN      
                     BEGIN TRAN;      
                     SELECT @EmailBody = TemplateFile      
                     FROM TemplateMaster WITH (NOLOCK)      
                     WHERE TemplateID = @EmailTemplateID;      
                     IF(@EmailTemplateID = 78)      
                         BEGIN      
                             SET @EmailBody = REPLACE(@EmailBody, '#FirstName#', ISNULL(@FirstName, ''));      
                             SET @EmailBody = REPLACE(@EmailBody, '#JobTitle#', ISNULL(@JobTitle, ''));      
                             SET @EmailBody = REPLACE(@EmailBody, '#CurrentOpenings#', ISNULL(@WebUrl, ''));      
        SET @EmailBody = REPLACE(@EmailBody, '#JobCodeUrl#', ISNULL(@RangamCareerSiteUrl, ''));      
                         END;      
                     ELSE      
                     IF(@EmailTemplateID = 81)      
                         BEGIN      
                             SET @EmailBody = REPLACE(@EmailBody, '#FirstName#', ISNULL(@FirstName, ''));      
                             SET @EmailBody = REPLACE(@EmailBody, '#JobTitle#', ISNULL(@JobTitle, ''));      
                             SET @EmailBody = REPLACE(@EmailBody, '#CurrentOpenings#', ISNULL(@WebUrl, ''));      
        SET @EmailBody = REPLACE(@EmailBody, '#JobCodeUrl#', ISNULL(@RangamCareerSiteUrl, ''));      
                         END;      
             
       SET @EmailBody = REPLACE(@EmailBody, '#UserName#', ISNULL(@CurrentUserName, ''));      
       SET @EmailBody = REPLACE(@EmailBody, '#UserEmail#', ISNULL(@CurrentUserEmail, ''));      
      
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
                      @EmailTo,      
                     (      
                         SELECT TemplateTitle      
                         FROM TemplateMaster WITH (NOLOCK)      
                         WHERE TemplateID = @EmailTemplateID      
                     ),      
                      @EmailBody,      
                      GETDATE(),      
                      1,      
                      @RequirementID,      
                      @AutoGenratedSourceProsUserId,      
                      @CompanyID      
                     );      
                     SET @EmailToCandidateID = IDENT_CURRENT('EmailToCandidate');      
                     IF(@EmailToCandidateID > 0      
                        AND @CandidateID != 0)      
                         BEGIN      
                             INSERT INTO [dbo].[EmailToCandidateTxn]      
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
                     COMMIT TRAN;      
    SELECT 1 AS 'Result';      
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

