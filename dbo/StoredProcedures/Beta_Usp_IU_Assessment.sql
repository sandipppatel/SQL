
CREATE PROCEDURE [Beta_Usp_IU_Assessment]
-- =============================================
-- Author		: HARESH KYADA
-- Create date	: 22-10-2018
-- Description	: Insert ASSESMENT WITHOUT EMAIL 

-- Updated by : Sweta  Rana
-- Date : Dec 6 2022
-- Colling period time return 1 in Line 82 when EEdate of candiadte was null i.e. candidate who has accepted the offer but was then moved to not hired.
-- =============================================
@CandidateIDs VARCHAR(max) = NULL
,@RequirementID INT = NULL
,@UserID INT=0
,@PriorityID INT  = 0
,@CompanyID TINYINT=0	  
AS
BEGIN
	BEGIN TRY
	-- SET NOCOUNT ON added to prevent extra result sets from
	
	SET NOCOUNT ON;
	
	DECLARE @EmailToCandidateID INT=0
	DECLARE @CandidateID INT=NULL
	DECLARE @min INT
    DECLARE @max INT
	IF @PriorityID=0 
		BEGIN
			SET @PriorityID=4 --defualt 4 from requirement
		END
    

	IF OBJECT_ID('tempdb..#TempCandidate') IS NOT NULL
	BEGIN
		DROP TABLE #TempCandidate
	END

	CREATE TABLE #TempCandidate (rowId INT IDENTITY,CandidateID INT,EmpEndDate DATETIME NULL,IsCoolingPeriod BIT )

	--BEGIN TRAN
		
		DECLARE @ClientCoolingOffPeriod INT
		DECLARE @ClientID INT
		
		SELECT @ClientCoolingOffPeriod=cm.CoolingOffPeriod,@ClientID=cm.ClientID 
		FROM RequirementMaster rm  WITH (NOLOCK) 
		INNER JOIN ClientMaster cm  WITH (NOLOCK)  on rm.ClientID=cm.ClientID 
		WHERE rm.RequirementID=@RequirementID 
		AND cm.CoolingOffPeriod IS NOT NULL

		INSERT INTO #TempCandidate(CandidateID,IsCoolingPeriod)
		SELECT  cm.CandidateID,0
		FROM CandidateMaster cm 
		INNER JOIN dbo.DelimitedSplit8K(@CandidateIDs,';') cid
			ON cid.Item=cm.CandidateID		
		

		--=========Exclude candidate cooling period of requirement client====================================
		;WITH tmpemp as (SELECT s.CandidateID,enddate.EEDate
			FROM Selection S WITH (NOLOCK)
			INNER JOIN MultipleSelection ms WITH (NOLOCK) 
				 ON ms.SelectionID= s.SelectionID
			INNER JOIN OfferAcceptedTXN otxn WITH (NOLOCK)  ON otxn.MultipleSelectionID =ms.MultipleSelectionID
			INNER JOIN EmploymentOfferAcceptedTXN eot WITH (NOLOCK)  ON eot.OfferAcceptedTXNID= otxn.OfferAcceptedTXNID		
			INNER JOIN RequirementMaster rm WITH (NOLOCK)  ON rm.RequirementID = s.RequirementID
			INNER JOIN #TempCandidate tc  On tc.CandidateID= s.CandidateID
			LEFT OUTER JOIN (SELECT EmploymentOATXNID , EmploymentExpectedEndDate AS EEDate
						FROM EmploymentEnd ED WITH(NOLOCK) 
						WHERE ModifiedDate = (SELECT MAX(ED1.ModifiedDate) FROM EmploymentEnd ED1 WITH(NOLOCK)
							WHERE ED.EmploymentOATXNID = ED1.EmploymentOATXNID GROUP BY ED1.EmploymentOATXNID)
							
			) enddate ON enddate.EmploymentOATXNID = eot.EmploymentOATXNID 
			WHERE rm.ClientID=@Clientid
			)
		
		UPDATE #TempCandidate set EmpEndDate=t1.EEDate,
		IsCoolingPeriod=CASE WHEN ISNULL(DATEADD(MONTH,ISNULL(@ClientCoolingOffPeriod,0),t1.EEDate),0)<=GETDATE() THEN 0 ELSE 1 END	 -- Updated By sweta -- Dec 6 2022-- Candidates who accepted the offer but were not hired has EEDate, ao this line returned 1 when EEdate was null		
		FROM tmpemp t1 WHERE t1.CandidateID=#TempCandidate.CandidateID
		--=====================================================================
		
		--=====================================================================
		--REOMVE FLAG CANDIDATE Archive = 4, Blacklist = 8, Unsubscribe = 11, DNC = 14
		DELETE FROM #TempCandidate  WHERE  CandidateID IN 
			(SELECT CandidateID FROM vw_FlagCandidateList)
		--=====================================================================

		--=====================================================================
		--Remove Candidate is already in assessment in selected REQUIREMENT
		DELETE FROM #TempCandidate  WHERE  CandidateID IN 
			(SELECT CandidateID FROM Selection WITH(NOLOCK) WHERE RequirementID=@RequirementID)
		--=====================================================================
		
		--Remove candidate is on cooling period on client
		DELETE FROM #TempCandidate WHERE IsCoolingPeriod=1
		--=================================================

		--REMOVE NOT REHIRABLE 
		DELETE FROM #TempCandidate WHERE CandidateID IN
			(SELECT DISTINCT c.CandidateID 
				FROM CandidateNotRehireable c WITH (NOLOCK) 
				INNER JOIN CandidateNotRehireableTxn CNR WITH (NOLOCK) 				
					ON c.CandidateNotRehireableID = CNR.CandidateNotRehireableID  
				INNER JOIN RequirementMaster  RM WITH (NOLOCK) 
					ON RM.ClientID = CNR.ClientID 				
				WHERE RM.RequirementID = @RequirementID 
			)

		--=======================================================


		---====insert into assessment 
		SELECT @min = MIN(rowId), @max = MAX(rowId)
		FROM #TempCandidate

		WHILE (@min <= @max)
			BEGIN
				--BEGIN TRANSACTION
					SELECT @CandidateID = CandidateID
					FROM #TempCandidate
					WHERE rowId = @min
				
				IF EXISTS
                     (
                         SELECT CandidateID
                         FROM CandidateMaster WITH (NOLOCK) 
                         WHERE CandidateID = @CandidateID
                               AND CompanyID=@CompanyID
                     )
				BEGIN
					IF NOT EXISTS
                     (
                         SELECT CandidateID
                         FROM Selection WITH (NOLOCK) 
                         WHERE CandidateID = @CandidateID
                               AND RequirementID = @RequirementID AND CompanyID=@CompanyID
                     )
					 BEGIN

							DECLARE @SelectionID INT
							INSERT INTO	Selection(CandidateID,PriorityID,RequirementID,SelectionDate,CompanyID)
							VALUES	(@CandidateID,@PriorityID,@RequirementID,GETDATE(),@CompanyID)
												
							--SingleSelection	
							SELECT @SelectionID=SCOPE_IDENTITY()
							INSERT INTO SingleSelection	(SelectionID,ActionID,CompanyID)
							VALUES	(@SelectionID,1,@CompanyID)						
												
							--MultipleSelection	
							INSERT INTO MultipleSelection(ActionTaken,ActionTakenDate,UserID,SelectionID,CompanyID)
								VALUES (1,GETDATE(),@UserID,@SelectionID,@CompanyID)
				
							EXEC [dbo].[Beta_Usp_IU_SelectionUserLogTxn]
								@SelectionID,@UserID,1,NULL,@CompanyID
						END
					END
				--COMMIT TRANSACTION					
				SET @CandidateID=0
				SET @min = @min + 1
			END
		--====================================================================
		DROP TABLE #TempCandidate
--	COMMIT TRAN
	END TRY       
	BEGIN CATCH
		EXEC dbo.uspErrorHandling 
	END CATCH;
END

GO

