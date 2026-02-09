
CREATE PROCEDURE [USP_IU_CandidateProjects_V2]
-- =============================================
--		Author : Sunil Jadhav
-- Create date : 23-01-2025
-- Description : Insert/update  CandidatProjects 
--==============================================
--DECLARE										  
	@CandidateID INT           =Null  ,
	@CandidateProjects CandidateProjectsType READONLY


AS
BEGIN
	BEGIN TRY

		SET NOCOUNT ON; 

	IF  Exists (SELECT 1 FROM CandidateMaster WITH (NOLOCK) WHERE CandidateID = @CandidateID  ) 	
	     BEGIN
	
	     	INSERT INTO CandidateProjects (
                       CandidateID
					  , ProjectTitle 
                      ,[Description]                   
                      ,ProjectDuration               
                      ,LinkofProject  
	     	                      )
             SELECT @CandidateID
			           ,ProjectTitle 
                      ,[Description]                   
                      ,ProjectDuration               
                      ,LinkofProject
                  FROM @CandidateProjects
          END

     
           		
										 
		SET NOCOUNT OFF;				 
	END TRY
	  BEGIN CATCH
		EXEC dbo.uspErrorHandling
	  END CATCH;
END

GO

