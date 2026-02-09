CREATE PROCEDURE [Usp_GetAll_CandidatePortalByResumeIDs]
	-- =============================================
	-- Author		: HARESH KYADA
	-- Create date	: 22-Jan-16
	-- Description	: Get All Record of dbo.CandidatePortal
	--Parameters	: Exec [Usp_GetAll_CandidatePortalByResumeIDs] 
	-- =============================================
	@PortalResumeIDs VARCHAR(MAX) = NULL
	
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;
		SELECT cp.PortalID
			,cp.PortalNameID
			,cp.PortalResumeID
			,cp.CandidateID
			,IsHired=CASE WHEN hired.CandidateID IS NOT NULL THEN 
					CONVERT(BIT,1)
				ELSE 
					CONVERT(BIT,0)
				END

		FROM CandidatePortal cp WITH (NOLOCK)
			LEFT JOIN vw_HiredCandidateList hired
				on hired.CandidateID=cp.CandidateID

		WHERE PortalResumeID IN(
								SELECT Data 
								FROM Split(@PortalResumeIDs,',')								
								)
		OPTION (MAXRECURSION 1000)
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

