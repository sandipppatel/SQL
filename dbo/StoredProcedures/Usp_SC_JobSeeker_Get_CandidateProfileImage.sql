

CREATE PROCEDURE  [Usp_SC_JobSeeker_Get_CandidateProfileImage]
-- =============================================
-- Author		: Haresh Kyada
-- Create date	: 22 SEPT 2022
-- Description	: Get candidate Profile pic
-- =============================================
@CandidateID INT=0
AS
BEGIN
	SET NOCOUNT ON;    
    BEGIN TRY		
		SELECT 
			FileName
			,FileExtension
			,FileType
			,FileContent
		FROM CandidateProfileImage WITH(NOLOCK)
		WHERE CandidateID=@CandidateID 
								
    END TRY
    BEGIN CATCH
        EXEC uspErrorHandling;
    END CATCH;
    SET NOCOUNT OFF;
END;

GO

