CREATE PROCEDURE [usp_Career_GetAll_CandidateJobLocation]
	-- =============================================
	-- Author		: Shailesh Desai
	-- Create date	: 07-Nov-2022
	-- Description	: CandidateJobLocation Get All
	--Parameters	: Exec [usp_Career_GetAll_CandidateJobLocation]
	-- =============================================	
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;	

		SELECT CandidateJobLocationID
				,CandidateJobLocationName
		FROM CandidateJobLocation WITH (NOLOCK)
		WHERE IsActive = 1
		ORDER BY CandidateJobLocationName ASC
		
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

