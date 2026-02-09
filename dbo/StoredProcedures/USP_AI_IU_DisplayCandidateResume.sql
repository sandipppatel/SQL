CREATE PROCEDURE [USP_AI_IU_DisplayCandidateResume] 
-- ============================================= 
--		Author : Sunil Jadhav 
-- Create date : 02-06-2023 
-- Description : Insert/update DisplayCandidateResume for AI team  
--============================================== 
--Change History 
--Sr,No         Name               Date              CAB ID/Reason                       Changes  
-- ============================================= 
--DECLARE 
@CompanyID INT=0, 
@CandidateID INT =0, 
@HTMLResumeContent VARCHAR (MAX)=NULL  
AS 
BEGIN 
	BEGIN TRY 
		SET NOCOUNT ON; 
		 
IF NOT EXISTS (SELECT 1 FROM DisplayCandidateResume WITH (NOLOCK)WHERE CandidateID = @CandidateID ) 
            BEGIN 
                --insert 
                      INSERT INTO [dbo].DisplayCandidateResume  
				        ( 
                          HTMLResumeContent, 
                          CandidateID, 
				      	  CompanyID 
                          ) 
                      VALUES ( 
                          @HTMLResumeContent 
                          ,@CandidateID 
				      	  ,@CompanyID 
                          ) 
            END 
                    --UPDATE 
            ELSE 
                 BEGIN 
                     UPDATE [dbo].DisplayCandidateResume 
                     SET HTMLResumeContent = @HTMLResumeContent 
                     ,CompanyID=@CompanyID 
                     WHERE CandidateID = @CandidateID AND CompanyID=@CompanyID 
                 END 
 
		SET NOCOUNT OFF; 
	END TRY 
	  BEGIN CATCH 
		EXEC dbo.uspErrorHandling 
	  END CATCH; 
END

GO

