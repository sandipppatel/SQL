

CREATE PROCEDURE [Usp_SC_Indicator_Dashboard_Counts] 
--===========================================================
--Author		: Haresh Kyada
--Updated On	: 02/14/2022
--Updated By	: Sunil Patel
--Description	: Get the count for Indicator dashboard
--Parameters	: Exec [Usp_SC_Indicator_Dashboard_Counts] 1340, '03/01/2021','03/31/2022'
--===========================================================
--DECLARE
@ClientID INT= 0,
@StartDate DATETIME= NULL, --'01/01/2021',
@EndDate DATETIME= NULL --'12/31/2021'
AS
    BEGIN
        BEGIN TRY
			SET NOCOUNT ON;
			DECLARE @InClientID INT=0;

			SET @EndDate = CAST(@EndDate+'23:59:59:999' AS DATETIME)
             
			IF @ClientID > 0
				BEGIN						
					SELECT @InClientID = ISNULL(ClientID,-1) from ClientAtsTxn WITH(NOLOCK) WHERE MappingClientID=@ClientID 					
					SET @ClientID = @InClientID						
				END
				
			DECLARE @ByLocation INT=0
			DECLARE @ByDepartment INT=0
			DECLARE @TotalRequirement INT=0
			DECLARE @TotalCandidate INT=0
			DECLARE @TotalOpenJobSA INT=0
			DECLARE @TotalClosedJobSA INT=0
			DECLARE @TotalHired INT=0
			DECLARE @Revenue DECIMAL(18,2)

			--total number of location based on my job order
			SELECT @ByLocation=COUNT(0) FROM
			(SELECT Count(0)a
				FROM RequirementMaster RM WITH (NOLOCK)
				INNER JOIN vw_RequirementLocation RL WITH (NOLOCK)
					ON RL.RequirementID=RM.RequirementID
				INNER JOIN AddressMAster AM WITH(NOLOCK)
					ON AM.AddressID=Rl.AddressID
				WHERE RM.ClientID = @ClientID
					AND (RM.CreatedDate>=@StartDate AND RM.CreatedDate<=@EndDate)
				GROUP BY AM.ZipcodeID)S

			--total number of Depratment based on my job order
			SELECT @ByDepartment= COUNT(0) 
			FROM RequirementMaster RM WITH (NOLOCK)
				WHERE RM.ClientID = @ClientID
					AND (RM.CreatedDate>=@StartDate AND RM.CreatedDate<=@EndDate)
				GROUP BY RM.DepartmentID

			--Total number of requirement
			SELECT @TotalRequirement=COUNT(0) FROM requirementmaster RM WITH(NOLOCK)
			WHERE RM.ClientID=@ClientID
				AND (RM.CreatedDate>=@StartDate AND RM.CreatedDate<=@EndDate)

			--total Number of Candidate
			
			SELECT @TotalCandidate=COUNT(0) FROM candidatemaster CM with(nolock)
				INNER JOIN Selection S WITH(NOLOCK)
					ON S.CandidateID=CM.CandidateID
				INNER JOIN RequirementMaster RM WITH (NOLOCK)
					ON RM.RequirementID=S.RequirementID
				WHERE RM.ClientID = @ClientID
				AND (S.SelectionDate>=@StartDate AND S.SelectionDate<=@EndDate)
				--GROUP BY RM.DepartmentID

			--Total number of open jobs
			 SELECT  @TotalOpenJobSA=COUNT(RM.RequirementID)
						FROM dbo.RequirementMaster RM WITH (NOLOCK)
							INNER JOIN RequirementStatusTxn RST WITH (NOLOCK) ON RM.RequirementID = RST.RequirementID
								AND RST.StatusID = 1 AND RST.StatusID <> 7				
						WHERE RM.ClientID = @ClientID
							AND (RM.CreatedDate>=@StartDate AND RM.CreatedDate<=@EndDate)
							AND NOT EXISTS
								( SELECT 1 FROM RequirementPipelinetxn WITH (NOLOCK)
								  WHERE PipeLinedRequirementID = RM.RequirementID);

			--Total number of closed jobs
			 SELECT  @TotalClosedJobSA=COUNT(RM.RequirementID)
						FROM dbo.RequirementMaster RM WITH (NOLOCK)
							INNER JOIN RequirementStatusTxn RST WITH (NOLOCK) ON RM.RequirementID = RST.RequirementID
								AND RST.StatusID = 3
						WHERE RM.ClientID = @ClientID       
							AND (RM.CreatedDate>=@StartDate AND RM.CreatedDate<=@EndDate)
			
			
			--Hired
			SELECT @TotalHired = COUNT(0)
						FROM dbo.Selection AS S WITH (NOLOCK)
							INNER JOIN dbo.SingleSelection SS WITH (NOLOCK) ON SS.SelectionID = S.SelectionID
							INNER JOIN dbo.MultipleSelection AS MS WITH (NOLOCK) ON S.SelectionID = MS.SelectionID
							INNER JOIN DBO.RequirementMaster RM WITH (NOLOCK) ON S.RequirementID = RM.RequirementID
							INNER JOIN RequirementStatusTxn RST WITH (NOLOCK) ON RM.RequirementID = RST.RequirementID
							LEFT JOIN dbo.OfferAcceptedTxn AS OAT WITH (NOLOCK) ON OAT.MultipleSelectionID = MS.MultipleSelectionID
							LEFT JOIN dbo.OfferAcceptedMaster AS OAM WITH (NOLOCK) ON OAM.OfferAcceptedID = OAT.OfferAcceptedID
							INNER JOIN UserMaster UM WITH (NOLOCK) ON um.UserID = Ms.UserID
							LEFT JOIN EmploymentOfferAcceptedTXN EOATXN WITH (NOLOCK) ON EOATXN.OfferAcceptedTXNID = OAT.OfferAcceptedTXNID
							LEFT OUTER JOIN EmploymentProjectStatusDetail EPSD WITH (NOLOCK) ON EPSD.EmploymentOATXNID = EOATXN.EmploymentOATXNID
							LEFT JOIN Employment E WITH (NOLOCK) ON E.EmploymentOATXNID = EOATXN.EmploymentOATXNID
							INNER JOIN vw_RequirementLocation AS ReqLocation WITH (NOLOCK) ON ReqLocation.RequirementID = RM.RequirementID				
						WHERE ((EPSD.EmploymentProjectStatusMasterID IN(1) AND OAM.HiringStatusID = 2 AND SS.ActionID = 7 AND Ms.ActionTaken = 7		   
							   ) OR (EPSD.EmploymentProjectStatusMasterID IN (3,6,8,9,11,12,13)))
							AND RST.StatusID <> 7
							AND RM.ClientID = @ClientID
							AND (RM.CreatedDate>=@StartDate AND RM.CreatedDate<=@EndDate)
                
			;WITH Durations as  (SELECT  
					CASE WHEN PATINDEX('%[year]%',RequirementDuration)>0   THEN 
						12
					WHEN PATINDEX('%[month]%',RequirementDuration)>0   THEN 
						1
						ELSE 
						0
						END  AS months
					,TotalDuarations=SUBSTRING(RequirementDuration, PATINDEX('%[0-9]%', RequirementDuration), PATINDEX('%[0-9][^0-9]%', RequirementDuration + 't') - PATINDEX('%[0-9]%',RequirementDuration) + 1)
					,RequirementID	
					FROM dbo.RequirementMaster RM WITH (NOLOCK)
					WHERE RM.ClientID=@ClientID
						AND (RM.CreatedDate>=@StartDate AND RM.CreatedDate<=@EndDate)
					)
				,Revenue  AS (
					SELECT 
					Months
					,TotalDuarations
					,RequirementHoursPerWeek
					,Total=((RequirementHoursPerWeek)  --(1 month *4 )*20=80*10=800*2=1600
						* (CASE WHEN ISNULL(BillRateFromClient,0)>0 THEN 
							CASE WHEN RR.PayRateTypeID=5 THEN (BillRateFromClient/52)/40 --hourly
							WHEN RR.PayRateTypeID=4 THEN ((BillRateFromClient*12)*52)/40  --hourly
							WHEN RR.PayRateTypeID=3 THEN (BillRateFromClient/80)--hourly
							WHEN RR.PayRateTypeID=2 THEN (BillRateFromClient/40)--houry
							ELSE 
								ISNULL(BillRateFromClient,0)
							END
						ELSE 
							ISNULL(BillRateFromClient,0)				
						END))*RM.PositionsOpened
						FROM dbo.RequirementMaster RM WITH (NOLOCK)
							INNER JOIN RequirementRate RR WITH (NOLOCK)
								ON RR.RequirementID=RM.RequirementID
							INNER JOIN PayRateTypeMaster PM WITH(NOLOCK)
								ON PM.PayrateTypeID=RR.PayrateTypeID
							Inner Join RequirementShiftTimings RS with(NOLOCK)
								ON Rs.RequirementID=RM.RequirementID
							INNER JOIN Durations d 
								ON d.RequirementID=RM.RequirementID
							WHERE RM.ClientID=@ClientID
								AND (RM.CreatedDate>=@StartDate AND RM.CreatedDate<=@EndDate)
							)
			SELECT @Revenue=SUM(TotalDuarations * months *4 * Total) FROM Revenue				
				    
			SELECT ByLocation=@ByLocation
			,ByDepartment =@ByDepartment 
			,TotalRequirement=@TotalRequirement
			,TotalCandidate=@TotalCandidate
			,TotalOpenJobSP=@TotalOpenJobSA
			,TotalClosedJobSP=@TotalClosedJobSA
			,TotalHiredSP=@TotalHired 
			,Revenue=@Revenue        
			SET NOCOUNT OFF;
	END TRY
	BEGIN CATCH
		EXEC uspErrorHandling;
	END CATCH;
END;

GO

