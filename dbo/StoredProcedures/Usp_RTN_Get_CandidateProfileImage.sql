

CREATE PROCEDURE [Usp_RTN_Get_CandidateProfileImage]
	/*
Author		: Haresh Kyada
Created On	: 01/09/2018
Description	: [Get the current candidate profile image]
Parameters	:
			EXEC  [dbo].[Usp_RTN_Get_CandidateProfileImage]
				//Will provide you param soon		
*/
	--@CandidateProfileImageID int = 0,
	@CandidateID INT = 0	
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON
		 
		
		SELECT TOP 1 [CandidateProfileImageID]
			,[CandidateID]
			,[FileName]
			,[FileExtension]
			,[FileType]
			,[FileContent]
			,[CreatedDate]
			,[FilePath]
		FROM [dbo].[CandidateProfileImage] WITH(NOLOCK) 
		WHERE CandidateID=@CandidateID
		ORDER BY CreatedDate DESC

		 
		 --IF @@TRANCOUNT = 0 
		 -- BEGIN
			-- SELECT * FROM DBO.UDF_GetSPStatusAndMessage(1,17)
		 -- END 

		SET NOCOUNT OFF
	END TRY
	BEGIN CATCH
		EXEC uspErrorHandling
			 --SELECT * FROM DBO.UDF_GetSPStatusAndMessage(0,165)
	END CATCH;
END

GO

