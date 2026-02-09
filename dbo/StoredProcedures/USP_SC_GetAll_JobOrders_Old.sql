
CREATE PROCEDURE [USP_SC_GetAll_JobOrders_Old]
--===========================================================
--Author		: Sunil Patel
--Updated On	: 2nd March 2022
--Description	: Get all job orders
--Parameters	: Exec [USP_SC_GetAll_JobOrders] 3462,'12/01/2021','09/25/2022'

--Update History
--Name : Haresh Kyada
--Date :05/05/2022
--Desc : remove uncommnet and add with(nolock)
--===========================================================
@ClientID INT=0 
,@StartDate DATETIME=NULL
,@EndDate DATETIME= NULL
AS
BEGIN
	BEGIN TRY
	 SET NOCOUNT ON;             	 		
		SELECT 
			RM.[RequirementID], 
			JTM.[JobTitleText], 
			SM.[StateName] AS [Location],
			--RM.[RequirementJobDescription] AS [JobDescription], 
			ISNULL(Candidate.CandidateCount, 0) CandidateCount,
			DM.DepartmentName,
			isnull(ScanViewMatch.ScannedViewCount,0) ScannedViewCount,
			ISNULL(Score.JobCollectionID,0) JobCollectionID,
			Score.JAIScore,
			Score.LAIScore
		FROM RequirementMaster RM WITH (NOLOCK) 
		INNER JOIN JobTitleMaster JTM WITH (NOLOCK) 
			ON RM.[JobTitleID] = JTM.[JobTitleID] 	  
		INNER JOIN RequirementStatusTxn RST WITH (NOLOCK) 
			ON RM.[RequirementID] = RST.[RequirementID] 
		LEFT JOIN RequirementLocation  RL WITH (NOLOCK) 
			ON RM.[RequirementID] = RL.[RequirementID] 
		LEFT JOIN DepartmentMaster DM WITH (NOLOCK) 
			ON DM.DepartmentID = RM.DepartmentID 
		LEFT JOIN AddressMaster AM WITH (NOLOCK) 
			ON RL.[AddressID] = AM.[AddressID]
		LEFT JOIN ZIPCodeMaster ZM WITH (NOLOCK) 
			ON AM.[ZIPCodeID] = ZM.[ZIPCodeID]
		LEFT JOIN CityMaster CTM WITH (NOLOCK) 
			ON ZM.[CityID] = CTM.[CityID]
		LEFT JOIN StateMaster SM WITH (NOLOCK) 
			ON CTM.[StateID] = SM.[StateID]
		LEFT JOIN (
			SELECT S.RequirementID,COUNT(0) CandidateCount 
			FROM candidatemaster CM WITH(NOLOCK) 
				INNER JOIN Selection S WITH(NOLOCK) ON S.CandidateID = CM.CandidateID 
			GROUP BY S.RequirementID
			) Candidate on Candidate.RequirementID = RM.[RequirementID] 
		LEFT JOIN (
			SELECT RCT.JobCollectionID,RCT.RequirementID 
				,CAST(ROUND(ISNULL(JCS.PAI, 0), 0) AS   INT) AS JAIScore,
				ISNULL(CAST(ROUND(JCS.LAI, 0) AS INT), 0) AS LAIScore
			FROM JobPostTxn  RCT WITH(NOLOCK)
			INNER JOIN JobCollectionScore  JCS WITH(NOLOCK) 
			ON RCT.JobCollectionID = JCS.JobCollectionID
		)Score on Score.RequirementID = RM.[RequirementID]
		LEFT JOIN (
			SELECT JobCollectionID,COUNT(0)ScannedViewCount FROM ScannedViewJob SVJ WITH(NOLOCK)
			GROUP BY JobCollectionID
		)ScanViewMatch on ScanViewMatch.JobCollectionID=Score.JobCollectionID 
		WHERE RM.ClientID = @ClientID 
			AND (RM.CreatedDate>=@StartDate AND RM.CreatedDate<=@EndDate)
			AND RST.StatusID = 1;
	
	SET NOCOUNT OFF;
	END TRY
	BEGIN CATCH
		EXEC dbo.uspErrorHandling;
	END CATCH;
END

GO

