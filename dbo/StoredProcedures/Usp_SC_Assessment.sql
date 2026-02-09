
CREATE PROCEDURE [Usp_SC_Assessment]
-- =============================================
-- Author:		Suchit Khunt
-- Create date: 26-05-2023
-- Description:	Applied job - Replica from Usp_RTN_Assessment
-- =============================================
	 @RequirementIDs VARCHAR(max) = NULL
	,@CandidateIDs VARCHAR(max) = NULL
	,@UserID INT = 0
	,@AccountType int=1 
	,@PriorityID int  = 4	
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON
		
		DECLARE @minReq INT
		DECLARE @maxReq INT
		DECLARE @minCan INT
		DECLARE @maxCan INT
		DECLARE @RequirementID INT
		DECLARE @CandidateID INT=0
		DECLARE @SelectionID INT
		Declare @ClientCoolingOffPeriod int
		Declare @EndDate datetime
		Declare @Clientid int  
		DECLARE @ActionID int = 0
		SET @ActionID = 2;

		/* Create Temp Table for Requirement IDs. */	
		DECLARE @tblRequirement 
				TABLE (
						rowId INT
						,RequirementID INT
					  )

		INSERT INTO @tblRequirement
		SELECT * 
			FROM dbo.split(@RequirementIDs, ',')where data<>0

		/* Create Temp Table for Candidate IDs. */	
		DECLARE @tblCandidate 
				TABLE (
						rowId INT
						,CandidateID INT
					  )

		INSERT INTO @tblCandidate
		SELECT * 
		FROM dbo.split(@CandidateIDs, ',') where DATA<>0 

		--DELETE UNSUBSCRIBE AND BLACKLISTED CANDIDATE 

		DELETE FROM @tblCandidate WHERE CandidateID IN(
			SELECT CandidateID FROM  vw_FlagCandidateList)


		/* SET  Value of Records of Temp Table for Requirement IDs. */	
		SELECT @minReq = 1, @maxReq = COUNT(rowid)
		FROM @tblRequirement


		/* SET  Value of Records of Temp Table for Candidate IDs. */	
		SELECT @minCan = 1, @maxCan = COUNT(rowid)
		FROM @tblCandidate

		

		WHILE (@minReq <= @maxReq)
		BEGIN
			SELECT @RequirementID = RequirementID
				FROM @tblRequirement
				WHERE rowId = @minReq
		
		 
								
			/* Get Candidate and insert inselection */
			WHILE (@maxCan >= @minCan)
				BEGIN
					SELECT @CandidateID = CandidateID
					FROM @tblCandidate
					WHERE rowId = @maxCan
					
					IF(@CandidateID<>0)
						BEGIN
											IF(NOT EXISTS(SELECT 1 FROM Selection WITH (NOLOCK) 
															WHERE RequirementID=@RequirementID 
															AND CandidateID=@CandidateID))
												BEGIN
												    DECLARE @CompanyID int = 0
												    SET @CompanyID = (SELECT CompanyID FROM CandidateMaster WITH(NOLOCK) WHERE CandidateID = @CandidateID)
													--Print 'Selection	'
													INSERT INTO	Selection(CandidateID,PriorityID,RequirementID,SelectionDate,CompanyID)
														VALUES	(@CandidateID,@PriorityID,@RequirementID,GETDATE(),@CompanyID)
												
													--SingleSelection	
													SELECT @SelectionID=scope_identity()
													INSERT INTO SingleSelection	(SelectionID,ActionID,CompanyID)
													VALUES	(@SelectionID,@ActionID,@CompanyID)						
												
													--MultipleSelection	
													INSERT INTO MultipleSelection(ActionTaken,ActionTakenDate,UserID,SelectionID,CompanyID)
													VALUES (@ActionID,GETDATE(),@UserID,@SelectionID,@CompanyID)
													

													-------------------Insert into  Tables ------------------------
													DECLARE @MultipleSelectionID INT=0
													   SELECT @MultipleSelectionID=scope_identity()
												
										 
												IF NOT EXISTS
												(
													SELECT 1
													FROM CandidateSelfApplied WITH (NOLOCK)
													WHERE MultipleSelectionID = @MultipleSelectionID
												)
												BEGIN
													INSERT INTO CandidateSelfApplied
													(
														MultipleSelectionID,
														AppliedByCandidate
													)
													VALUES
													(
														@MultipleSelectionID,
														1
													)
												 
											 -- End CAB 7469
											 END

													   IF NOT EXISTS
															  (
																 SELECT 1
																 FROM ProspectiveTXN WITH (NOLOCK)
																 WHERE MultipleSelectionID = @MultipleSelectionID
															  )AND @ActionID = 2
																 BEGIN
																	INSERT INTO [dbo].[ProspectiveMaster]
																	(ContractTypeID,
																	 ProspectiveDistanceInMiles,
																	 Amount,
																	 PayRateID,
																	 [Availability],
																	 Comments,
																	 CompanyID --Added by Drashti on 31st may 2017
																	)
																	VALUES
																	(
																	ISNULL((
																	    SELECT TOP 1 ContractTypeID 
																	    FROM RequirementContractTypeTxn WITH (NOLOCK)
																	    WHERE RequirementID = @RequirementID ORDER BY RequirementContractTypeTxnId DESC
																	),null) ,
																	10.0,
																    ISNULL( (
																	    SELECT PayRateToCandidate
																	    FROM RequirementRate WITH (NOLOCK)
																	    WHERE RequirementID = @RequirementID
																	),0),
																	ISNULL((
																	    SELECT PayRateTypeID
																	    FROM RequirementRate WITH (NOLOCK)
																	    WHERE RequirementID = @RequirementID
																	),null),
																	NULL,
																	NULL,
																	@CompanyID--Added by Drashti on 31st may 2017
																	);
																	DECLARE @ID int = 0
																	SET @ID = IDENT_CURRENT('ProspectiveMaster');
																	IF(@ID <> 0)
																	    BEGIN
																		   INSERT INTO [dbo].ProspectiveTXN
																		   (MultipleSelectionID,
																		    ProspectiveID,
																		    CompanyID--Added by Drashti on 31st may 2017
																		   )
																		   VALUES
																		   (@MultipleSelectionID,
																		    @ID,
																		    @CompanyID--Added by Drashti on 31st may 2017
																		   );
																	    END;
																 END;   
													   

													    IF  @ActionID = 3 ----------@CompanyID <> 1 AND @CompanyID <> 0
																 BEGIN
																	INSERT INTO SubmissionMaster
																	(BillRateFromClient,
																	 PayRateToCandidate,
																	 PayRateTypeID,
																	 SubmissionStatus,
																	 IsReadyForBackgroundCheck,
																	 IsReadyForDrugTest,
																	 CompanyID
																	)
																		  SELECT ISNULL(BillRateFromClient, 0),
																			    ISNULL(PayRateToCandidate, 0),
																			    ISNULL(PayRateTypeID, 1),
																			    1,
																			    1,
																			    1,
																			    @CompanyID
																		  FROM RequirementRate
																		  WHERE RequirementID = @RequirementID;

																	DECLARE @SubmissionID INT= 0;
																	SELECT @SubmissionID = SCOPE_IDENTITY();

																	INSERT INTO SubmissionTXN
																		   (MultipleSelectionID,
																		    SubmissionID
																		   )
																		  SELECT @MultipleSelectionID,
																			    @SubmissionID;
																 END;
													 
																 
												END
						 
						END
					SET @CandidateID=0
					SET @maxCan = @maxCan - 1					
				END
			SET @minReq = @minReq + 1
		END
	END TRY

	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO

