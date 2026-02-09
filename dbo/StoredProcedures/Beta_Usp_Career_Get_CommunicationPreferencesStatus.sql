
CREATE PROCEDURE [Beta_Usp_Career_Get_CommunicationPreferencesStatus]  
-- =============================================  
-- Author      : [Srishti Gaur]  
-- Create date : [04/06/2024]  
-- Description : Get Communication Preferences Status  
-- =============================================  
    @CandidateID INT  
AS  
BEGIN  
    BEGIN TRY  
        SET NOCOUNT ON;  
  
       SELECT  
		CandidateFlags = REPLACE(
							STUFF((  
								SELECT ', ' + CONVERT(VARCHAR, CF.FlagID)  
								FROM CandidateFlag CF WITH (NOLOCK)  
								WHERE CF.CandidateID = CM.CandidateID  
								FOR XML PATH ('')), 1, 2, ''), 
								', ', ','),  
		Comment = (SELECT TOP 1 Comment  
				FROM CandidateFlag CF WITH (NOLOCK)  
				WHERE CF.CandidateID = CM.CandidateID  
				 AND (Comment IS NOT NULL OR Comment <> '')  
              )  
	FROM CandidateMaster CM WITH(NOLOCK)
	WHERE CM.CandidateID = @CandidateID;
 
    END TRY  
    BEGIN CATCH  
        -- Handle errors here  
        EXEC dbo.uspErrorHandling;  
        RETURN 0;  
    END CATCH;  
END;

GO

