CREATE PROCEDURE [dbo].[Beta_Usp_SPBoard_OfferStage] 
	/*
	Author		: Nehal.
	Created On	: 06/14/2021
	Description	: Get Offer Stage Board...
	Parameters	: 
	Exec [Beta_Usp_SPBoard_OfferStage] 
		@StartDate = '05/29/2022', 
		@EndDate = '06/04/2022',
		@udtAllREQparam udt_AllREQ_IDs READONLY

	Changed History
	SrNo	Updated Date		Updated By			DESC
	1		27/Jun/2023			Sandip Patel		Add rejection count 	
	*/
	@StartDate DATETIME = NULL
	,@EndDate DATETIME = NULL
	,@CompanyID INT  = 1
	,@udtAllREQparam [dbo].[AllRequirementIDsType] READONLY
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		SET @EndDate=DATEADD(ms, 86399997,@EndDate);
		
		CREATE TABLE #AllReqIDs(RequirementID INT);
		INSERT INTO #AllReqIDs SELECT RM.RequirementID FROM @udtAllREQparam RM
			INNER JOIN RequirementStatusTxn RST WITH (NOLOCK) ON RST.RequirementID = RM.RequirementID 
				Where RST.StatusID not in (5,7,8,10,12,13,14,15)   OPTION(RECOMPILE);
			 
 

		CREATE NONCLUSTERED INDEX [IX_#TempAllReqIDs]
				ON #AllReqIDs ([RequirementID]);

		DECLARE @InProgress INT 
			,@InProgressOnBoarding INT
			,@Hired INT
			,@NotHired INT
			,@NotHiredDueToCovid INT
			,@TotalConcluded INT
			,@HeadCount INT
			,@ActiveHeadCount INT
			,@RejectionCount INT
		
		SELECT @InProgress =  COUNT(1) 
		FROM [dbo].[VW_OfferAccepted] vwoa --[VW_OnBorading]  -- Added This View for the actual Offer Accepted Count ON 24 Nov 2022
			INNER JOIN #AllReqIDs CAR WITH(NOLOCK) ON CAR.RequirementID = vwoa.RequirementID
		WHERE vwoa.ActionTakenDate BETWEEN  @StartDate AND @EndDate
					
		SELECT @InProgressOnBoarding =  COUNT(1) 
		FROM [dbo].[VW_OnBorading] vwob
			INNER JOIN #AllReqIDs CAR WITH(NOLOCK) ON CAR.RequirementID = vwob.RequirementID
		WHERE vwob.ActionTakenDate BETWEEN  @StartDate AND @EndDate -- Added This Condition for filter Date wise Count ON 24 Nov 2022

		SELECT @Hired = COUNT(1)
		FROM [dbo].[VW_Hired] vwh
			INNER JOIN #AllReqIDs CAR WITH(NOLOCK) ON CAR.RequirementID = vwh.RequirementID
		WHERE ActionTakenDate BETWEEN @StartDate AND @EndDate
			

		CREATE Table #TempNotHired(RequirementID int, ActionTakenDate date, ActionTakenByUserID int, ReasonForNotHiredID int)
		INSERT INTO #TempNotHired
			SELECT RequirementID, ActionTakenDate, ActionTakenByUserID, ReasonForNotHiredID
			FROM [dbo].[VW_NotHired]
			 
		SELECT @NotHired = COUNT(1) 
		FROM #TempNotHired vwnh
			INNER JOIN #AllReqIDs CAR WITH(NOLOCK) ON CAR.RequirementID = vwnh.RequirementID
		WHERE vwnh.ActionTakenDate BETWEEN  @StartDate AND @EndDate
				
		SELECT @RejectionCount = Count(1)
		FROM VW_Rejection RJ 
			INNER JOIN #AllReqIDs CAR WITH(NOLOCK) ON CAR.RequirementID = RJ.RequirementID
		WHERE RJ.ActionTakenDate BETWEEN  @StartDate AND @EndDate


		SELECT @NotHiredDueToCovid = COUNT(1) 
		FROM #TempNotHired vwnh
			INNER JOIN #AllReqIDs CAR WITH(NOLOCK) ON CAR.RequirementID = vwnh.RequirementID
		WHERE (vwnh.ReasonForNotHiredID=11) AND vwnh.ActionTakenDate BETWEEN  @StartDate AND @EndDate

		CREATE Table #TempConcluded(ClientID int, RequirementID int, ActionTakenDate date, ActionTakenByUserID int, EmploymentProjectStatusMasterID int)
		INSERT INTO #TempConcluded
			SELECT ClientID, RequirementID, ActionTakenDate, ActionTakenByUserID, EmploymentProjectStatusMasterID
			FROM [dbo].[VW_Concluded]

		SELECT @TotalConcluded = COUNT(1)
		FROM #TempConcluded tempConcluded
			INNER JOIN #AllReqIDs CAR WITH(NOLOCK) ON CAR.RequirementID = tempConcluded.RequirementID
		WHERE tempConcluded.ActionTakenDate BETWEEN @StartDate AND @EndDate
			AND tempConcluded.EmploymentProjectStatusMasterID NOT IN (1,10,11)
			
		SELECT @HeadCount = COUNT(1)
		FROM [dbo].[VW_ActiveHeadCount] vwahc
		WHERE 
			  (    
				 (    
				 CAST(vwahc.EmploymentStartDate AS DATE) <= CAST(@StartDate AS DATE)    
				  AND CAST(vwahc.EEDate AS DATE) >= CAST(@EndDate AS DATE)    
				 ) 
				 OR (    
					(CAST(vwahc.EmploymentStartDate AS DATE) Between CAST(@StartDate AS DATE)    
							and CAST(@EndDate AS DATE))
				 OR
					(CAST(vwahc.EEDate AS DATE) Between CAST( @StartDate AS DATE)    
							and CAST(@EndDate AS DATE))
				 )    
				)    
    
				AND CompanyID = @CompanyID   

		SELECT @ActiveHeadCount = COUNT(1)
		FROM [dbo].[VW_ActiveHeadCount] s
				WHERE s.CompanyID = @CompanyID
				      AND  ((( s.CompanyID  = 1 and EmploymentProjectStatusMasterID in (1,10,11) ))  
			          OR (s.CompanyID  = 14 and EmploymentProjectStatusMasterID in (1,16)))  
		
		SELECT @InProgress as InProgress
			,@InProgressOnBoarding as InProgressOnBoarding
			,@Hired as Hired
			,@NotHired as NotHired
			,@NotHiredDueToCovid as NotHiredDueToCovid
			,@TotalConcluded as TotalConcluded
			,@HeadCount as HeadCountonBilling
			,@ActiveHeadCount as HeadCountonBillingStatic
			--,@RejectionCount as Rejection

		DROP TABLE #AllReqIDs;
		DROP TABLE #TempNotHired;
		DROP TABLE #TempConcluded;
	
	SET NOCOUNT OFF
	END TRY
	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO

