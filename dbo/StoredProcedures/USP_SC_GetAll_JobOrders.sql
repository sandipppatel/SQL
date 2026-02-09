
CREATE PROCEDURE [USP_SC_GetAll_JobOrders]
--===========================================================
--Author		: Sunil Patel
--Updated On	: 29th Sept 2022
--Description	: Get all job orders
--Parameters	: Exec [USP_SC_GetAll_JobOrders] 331,'12/01/2020','12/25/2022'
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
			ISNULL(Candidate.CandidateCount, 0) CandidateCount,
			DM.DepartmentName,
			CONVERT(int,RI.AAI) AS JAIScore, 
			CONVERT(int,RI.TAI) AS LAIScore,
			ISNULL(RI.RequirementID,0) AS ScoreRequirementID
			,TalentChannelID=3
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
		LEFT JOIN RequirementIndicator RI WITH (NOLOCK) ON RI.RequirementID =RM.RequirementID	

		WHERE RM.ClientID = @ClientID 
			AND (RM.CreatedDate>=@StartDate AND RM.CreatedDate<=@EndDate)
			AND RST.StatusID != 2;
	
	SET NOCOUNT OFF;
	END TRY
	BEGIN CATCH
		EXEC dbo.uspErrorHandling;
	END CATCH;
END

GO

