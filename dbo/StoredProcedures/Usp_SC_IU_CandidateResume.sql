

    
CREATE PROCEDURE [Usp_SC_IU_CandidateResume]  
-- =============================================  
-- Author   : Aravindhan  
-- Create date  : 22-Nov-2023  
-- Description  : Insert/update Candidate Resume  
-- Add the parameters for the stored procedure here   
  
/*-----------------------------------------------------  
History  
-------   
Author   Date   Description  
-----------------------------------------------------  
  
-- =============================================  
*/  
@CandidateID          INT            = 0,  
@ResumeLabel          VARCHAR(100)   = NULL,  
@ResumeContent        VARCHAR(MAX)   = NULL  
AS   
     BEGIN  
         BEGIN TRY  
       -- SET NOCOUNT ON added to prevent extra result sets from  
             SET NOCOUNT ON;  
             BEGIN TRANSACTION;  
             IF(@CandidateID <> 0)  
                 BEGIN  
                      
                     DECLARE @ResumeID INT= 0;  
                     IF NOT EXISTS  
                     (  
                         SELECT 1  
                         FROM CandidateResume WITH (NOLOCK)  
                         WHERE CandidateID = @CandidateID  
                     )   
                         BEGIN  
                              
                             INSERT INTO [dbo].CandidateResume  
                             (ResumeLabel,  
                              ResumeContent,  
                              CreatedDate,  
                              CandidateID  
                             )  
                             VALUES  
                             (@ResumeLabel,  
                              @ResumeContent,  
                              GetDate(),  
                              @CandidateID  
                             );  
                             SET @ResumeID = IDENT_CURRENT('CandidateResume');  
                         END;  
                               
                       
                    ELSE IF @ResumeContent IS NOT NULL  
                         BEGIN  
                             UPDATE [dbo].CandidateResume  
                               SET  
                                   ResumeLabel = RTRIM(LTRIM(@ResumeLabel)),  
                                   ResumeContent = @ResumeContent,  
                                   CreatedDate = GetDate()  
                             WHERE CandidateID = @CandidateID;  
                             SELECT @ResumeID = ResumeID  
                             FROM CandidateResume WITH (NOLOCK)  
                             WHERE CandidateID = @CandidateID;  
                         END  
     ELSE IF @ResumeContent IS NULL  
        BEGIN  
                             SELECT @ResumeID = ResumeID  
                             FROM CandidateResume WITH (NOLOCK)  
                             WHERE CandidateID = @CandidateID;  
        END  
                 END;  
             COMMIT TRANSACTION;  
              
             SELECT @ResumeID AS ResumeID  
                     
         END TRY  
         BEGIN CATCH  
             IF @@TRANCOUNT > 0  
                 BEGIN  
                     ROLLBACK TRANSACTION;  
                 END;  
             EXEC dbo.uspErrorHandling;  
         END CATCH;  
     END;

GO

