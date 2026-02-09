
CREATE PROCEDURE [Usp_Requirement_CheckSubmission]
	/*
Author		: Haresh
Created On	: 27/08/2015
Description	: check actual submission on requirement if status OPEN/SLOTOVER
Parameters	:
			EXEC  [dbo].[Usp_Requirement_CheckSubmission]
				@RequirementID=33238		
*/
	@RequirementID int =null
	
AS
BEGIN
	BEGIN TRY
		---SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
		SET NOCOUNT ON

		;WITH tmp AS (SELECT rsTxn.StatusID
			,RM.ClientID
			,RM.DueDate
			,PositionsOpened=CASE WHEN RM.PositionsOpened IS NULL OR RM.PositionsOpened=0 THEN 1
						ELSE RM.PositionsOpened END 
			,Slots=CASE WHEN RM.Slots IS NULL OR RM.Slots=0 THEN 1
						ELSE RM.Slots END 	
			,ActualSubmission=(SELECT count(0)
					FROM Selection  S WITH(NOLOCK) 
						INNER JOIN MultipleSelection MS WITH(NOLOCK) ON MS.SelectionID=S.SelectionID AND ActionTaken=3
						INNER JOIN SubmissionTXN sTxn WITH(NOLOCK) ON sTxn.MultipleSelectionID=MS.MultipleSelectionID
						INNER JOIN SubmissionMaster SM WITH(NOLOCK) ON SM.SubmissionID=sTxn.SubmissionID 
						WHERE SM.SubmissionStatus=2 AND S.RequirementID=RM.RequirementID)
 			From RequirementMaster RM  WITH(NOLOCK) 
					INNER JOIN RequirementStatusTxn rsTxn WITH(NOLOCK) 
						ON rsTxn.RequirementID=RM.RequirementID
				WHERE RM.RequirementID=@RequirementID
			)
		
		--IF SUBMIT  0-- NOT MOVE TO SUBMITTED 
		-- IF SUBMIT 1-- MOVE SUBMISSION
		SELECT CASE WHEN ClientID=20 AND ISNULL(DATEDIFF(DAY,GETDATE(),DUEDATE),0)<=-1 THEN --DOITT-ITCS3 CLIENT FROM CLIENT MASTER NEED TO CHECK DUE DATE OF REQUIREMENT
					0					  
				ELSE
					CASE WHEN  StatusID<>6 THEN
						CASE WHEN  ActualSubmission >= ( slots * PositionsOpened) THEN 
							0 
						ELSE 
							1
						END 					
					ELSE 
						1
					END 
				END AS Submit
		 FROM tmp
		SET NOCOUNT OFF
	END TRY

	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO

