
CREATE PROCEDURE [USP_IU_CandidateAdditionalInformation_v2]
-- =============================================
--		Author : Sunil Jadhav
-- Create date : 23-01-2025
-- Description : Insert/update Candidate Additional Information 
--==============================================
--DECLARE										  
	@CandidateID INT           =Null  ,
	@CandidateAdditionalInformation  CandidateAdditionalInformationType  READONLY      


AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON; 

	IF  Exists (SELECT 1 FROM CandidateMaster WITH (NOLOCK) WHERE CandidateID =@CandidateID) 	
	     BEGIN	     
	     	INSERT INTO CandidateAdditionalInformation (
                       CandidateID
                      ,VolunteerExperience                 
                      ,Hobbies 
					  ,CreatedDate 
	     	                      )
             SELECT
                         @CandidateID
                       , VolunteerExperience      
                       , Hobbies    
					   ,GETDATE()
                  FROM @CandidateAdditionalInformation
          END

               
           		
										 
		SET NOCOUNT OFF;				 
	END TRY
	  BEGIN CATCH
		EXEC dbo.uspErrorHandling
	  END CATCH;
END

GO

