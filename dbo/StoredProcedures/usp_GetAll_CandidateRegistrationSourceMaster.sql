CREATE PROCEDURE [usp_GetAll_CandidateRegistrationSourceMaster]
	-- =============================================
	-- Author		: Jaimin Patel
	-- Create date	: 22-09-2022
	-- Description	: CandidateRegistrationSourceMaster Get All
	--Parameters	: Exec [usp_GetAll_CandidateRegistrationSourceMaster]
	-- =============================================	
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;		

		SELECT CandidateRegistrationSourceMasterId,
		SourceName 
		FROM CandidateRegistrationSourceMaster WITH (NOLOCK) where IsActive = 1
		order by SortingOrder asc

		OPTION (RECOMPILE);
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

