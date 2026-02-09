CREATE PROCEDURE [Beta_Usp_GetAll_Candidate_PortalByResumeIDs]
	-- =============================================
	-- Author		: HARESH KYADA
	-- Create date	: 22-Jan-16
	-- Description	: Get All Record of dbo.CandidatePortal
	--Parameters	: Exec [Usp_GetAll_CandidatePortalByResumeIDs] 
	-- =============================================
	@PortalResumeIDs VARCHAR(MAX) = NULL
	,@CompanyID TINYINT=0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		IF OBJECT_ID('tempdb..#PRID')IS NOT NULL
		BEGIN
		  DROP TABLE #PRID;
		END
		SELECT CONVERT(VARCHAR(100), Data) Data INTO #PRID FROM Split(@PortalResumeIDs,',')
		OPTION (MAXRECURSION 0); 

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
			LEFT JOIN Beta_vw_HiredCandidateList hired
				ON hired.CandidateID=cp.CandidateID
		WHERE CP.CompanyID=@CompanyID AND 
		EXISTS (Select 1 from #PRID WHERE Data = PortalResumeID)
		OPTION (RECOMPILE)


	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

