CREATE PROCEDURE [Beta_Usp_SPBoard_OffboardingStage] 
	/*
	Author		: Nehal.
	Created On	: 06/20/2021
	Description	: Get Offboarding Stage Board...
	Parameters	: 
	Exec [Beta_Usp_SPBoard_OffboardingStage] 
		@StartDate = '05/29/2022', 
		@EndDate = '06/04/2022',
		@udtAllREQparam udt_AllREQ_IDs READONLY
Update History:-
Srno.	UpdateBy		UpdatedOn			Comment
1.		Brijesh			26-Dec-2024			Concluded tile count mist-match resolved

	*/
	@StartDate DATETIME = NULL
	,@EndDate DATETIME = NULL
	,@udtAllREQparam [dbo].[AllRequirementIDsType] READONLY
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		SET @EndDate=DATEADD(ms, 86399997,@EndDate);
		
		CREATE TABLE #AllReqIDs(RequirementID INT);
		INSERT INTO #AllReqIDs SELECT RequirementID FROM @udtAllREQparam OPTION(RECOMPILE);

		CREATE NONCLUSTERED INDEX [IX_#TempAllReqIDs]
				ON #AllReqIDs ([RequirementID]);

		CREATE Table #TempForConcluded(ClientID int, RequirementID int, ActionTakenDate date, ActionTakenByUserID int, EmploymentProjectStatusMasterID int)
		INSERT INTO #TempForConcluded
			SELECT ClientID, RequirementID, ActionTakenDate, ActionTakenByUserID, EmploymentProjectStatusMasterID
			FROM [dbo].[VW_Concluded]

		DECLARE @Hired INT --For Retention Rate
			,@Concluded INT --For Retention Rate
			,@Terminated INT --For Retention Rate
			,@TotalHired DECIMAL(8,2)=0 --For Total Retention Rate
			,@TotalContractorResignation INT= 0 --For Total Retention Rate
			,@TotalTerminated INT= 0 --For Total Retention Rate

			,@ConvertToPermanent INT = 0
			,@ContractorResignation INT= 0
			,@TerminateDueToCovid INT = 0
		-------------------------------------------------RETENTION RATE-----------------------------------------------------------------------
		-------------------For calculating Retention Rate we need @Hired (From Offer Stage) , @Concluded and @Terminated----------------------
		SELECT @Hired = COUNT(1)
		FROM [dbo].[VW_Hired] vwh
			INNER JOIN #AllReqIDs CAR WITH(NOLOCK) ON CAR.RequirementID = vwh.RequirementID
		WHERE ActionTakenDate BETWEEN @StartDate AND @EndDate

		SELECT @Terminated = COUNT(1)
		FROM #TempForConcluded tempConcluded
			INNER JOIN #AllReqIDs CAR WITH(NOLOCK) ON CAR.RequirementID = tempConcluded.RequirementID
			INNER JOIN RequirementStatusTxn RST WITH (NOLOCK) ON RST.RequirementID=tempConcluded.RequirementID
		WHERE tempConcluded.EmploymentProjectStatusMasterID = 8
			AND CAST(tempConcluded.ActionTakenDate as DATE) BETWEEN CAST(@StartDate as DATE) AND CAST(@EndDate as DATE)
			AND tempConcluded.EmploymentProjectStatusMasterID NOT IN (1,10,11)
			AND RST.StatusID not in (5,7,8,10,12,13,14,15)  


		SELECT @Concluded = COUNT(1)
		FROM #TempForConcluded tempConcluded
			INNER JOIN #AllReqIDs CAR WITH(NOLOCK) ON CAR.RequirementID = tempConcluded.RequirementID
			INNER JOIN RequirementStatusTxn RST WITH (NOLOCK) ON RST.RequirementID=tempConcluded.RequirementID
		WHERE tempConcluded.EmploymentProjectStatusMasterID IN (2,3,4,5,6,7)
			AND RST.StatusID not in (5,7,8,10,12,13,14,15)  
			AND CAST(tempConcluded.ActionTakenDate as DATE)  BETWEEN CAST(@StartDate as DATE) AND CAST(@EndDate as DATE)
		-----------------------------------------------------------------------------------------------------------------------------------------
		
		--------------------------------------------------OVER ALL RETENTION RATE----------------------------------------------------------------
		SELECT @TotalHired = COUNT(1)
		FROM [dbo].[VW_Hired] vwh
			INNER JOIN #AllReqIDs CAR WITH(NOLOCK) ON CAR.RequirementID = vwh.RequirementID
		
		SELECT @TotalContractorResignation = COUNT(1)
		FROM #TempForConcluded tempConcluded
			INNER JOIN #AllReqIDs CAR WITH(NOLOCK) ON CAR.RequirementID = tempConcluded.RequirementID
			INNER JOIN RequirementStatusTxn RST WITH (NOLOCK) ON RST.RequirementID=tempConcluded.RequirementID
		WHERE tempConcluded.EmploymentProjectStatusMasterID IN (6)
			AND RST.StatusID not in (5,7,8,10,12,13,14,15)  

		SELECT @TotalTerminated = COUNT(1)
		FROM #TempForConcluded tempConcluded
			INNER JOIN #AllReqIDs CAR WITH(NOLOCK) ON CAR.RequirementID = tempConcluded.RequirementID
			INNER JOIN RequirementStatusTxn RST WITH (NOLOCK) ON RST.RequirementID=tempConcluded.RequirementID
		WHERE tempConcluded.EmploymentProjectStatusMasterID IN (8)
			AND RST.StatusID not in (5,7,8,10,12,13,14,15)  
		-----------------------------------------------------------------------------------------------------------------------------------------
		
		SELECT @ConvertToPermanent = COUNT(1)
		FROM #TempForConcluded tempConcluded
			INNER JOIN #AllReqIDs CAR WITH(NOLOCK) ON CAR.RequirementID = tempConcluded.RequirementID
			INNER JOIN RequirementStatusTxn RST WITH (NOLOCK) ON RST.RequirementID=tempConcluded.RequirementID
		WHERE tempConcluded.EmploymentProjectStatusMasterID IN (9)
			AND CAST(tempConcluded.ActionTakenDate as DATE) BETWEEN CAST(@StartDate as DATE) AND CAST(@EndDate as DATE)
			AND RST.StatusID not in (5,7,8,10,12,13,14,15)  

		SELECT @ContractorResignation = COUNT(1)
		FROM #TempForConcluded tempConcluded
			INNER JOIN #AllReqIDs CAR WITH(NOLOCK) ON CAR.RequirementID = tempConcluded.RequirementID
			INNER JOIN RequirementStatusTxn RST WITH (NOLOCK) ON RST.RequirementID=tempConcluded.RequirementID
		WHERE tempConcluded.EmploymentProjectStatusMasterID IN (6)
			AND CAST(tempConcluded.ActionTakenDate as DATE) BETWEEN CAST(@StartDate as DATE) AND CAST(@EndDate as DATE)
			AND RST.StatusID not in (5,7,8,10,12,13,14,15)  

		SELECT @TerminateDueToCovid = COUNT(1)
		FROM #TempForConcluded tempConcluded
			INNER JOIN #AllReqIDs CAR WITH(NOLOCK) ON CAR.RequirementID = tempConcluded.RequirementID
			INNER JOIN RequirementStatusTxn RST WITH (NOLOCK) ON RST.RequirementID=tempConcluded.RequirementID
		WHERE tempConcluded.EmploymentProjectStatusMasterID IN (12)
			AND CAST(tempConcluded.ActionTakenDate as DATE) BETWEEN CAST(@StartDate as DATE) AND CAST(@EndDate as DATE)
			AND RST.StatusID not in (5,7,8,10,12,13,14,15)  
		
		SELECT 
			RetentionRate=FORMAT((((CASE WHEN @Hired=0 THEN 100 ELSE @Hired END -(@Concluded+@Terminated))/CONVERT(DECIMAL(8,2),CASE WHEN @Hired=0 THEN 100 ELSE @Hired END ))*100),'N2'),
			OverAllRetentionRate=FORMAT((((CASE WHEN @TotalHired=0 THEN 100 ELSE @TotalHired END -(@TotalContractorResignation+@TotalTerminated))/CASE WHEN @TotalHired=0 THEN 100.0 ELSE @TotalHired END)*100),'N2')
			,@Concluded As Concluded
			,@Terminated As Terminated
			,@ConvertToPermanent As ConvertToPermanent
			,@ContractorResignation As ContractorResignation
			,@TerminateDueToCovid As TerminateDueToCovid

		DROP TABLE #AllReqIDs;
		DROP TABLE #TempForConcluded;
	
	SET NOCOUNT OFF
	END TRY
	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO

