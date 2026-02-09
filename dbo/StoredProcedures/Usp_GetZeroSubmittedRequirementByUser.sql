



CREATE PROCEDURE [Usp_GetZeroSubmittedRequirementByUser]
/*
	Author		:	Haresh Kyada
	Created date:	10-04-2017
	Description	:	Get Requirements list of zero submittion. 
 	Parameters	:	Exec [Usp_GetZeroSubmittedRequirementByUser]
*/
@UserID INT=0
AS
BEGIN
BEGIN TRY
		SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
		SET NOCOUNT ON;

		SELECT RM.RequirementID
			,RM.RequirementCode						
		FROM RequirementMaster RM	WITH(NOLOCK)
			INNER JOIN RequirementStatusTxn RST WITH(NOLOCK)
				ON RST.RequirementID=RM.RequirementID
			INNER JOIN RequirementUserTxn RUT WITH(NOLOCK)
				ON RUT.RequirementID=RM.RequirementID
			LEFT JOIN 
				(SELECT requirementID,COUNT(0) AS cnt FROM  Selection S 
					INNER JOIN SingleSelection SS WITH(NOLOCK)
						ON SS.SelectionID=S.SelectionID
					INNER JOIN MultipleSelection MS WITH(NOLOCK)
						ON MS.SelectionID=S.SelectionID
					Left Join SubmissionTXN ST WITH(NOLOCK)
						on ST.MultipleSelectionID=Ms.MultipleSelectionID
					Left join SubmissionMaster SM on SM.SubmissionID=St.SubmissionID
					WHERE ms.ActionTaken=3 and SM.SubmissionStatus =2
					GROUP BY RequirementID
				) AS S ON s.RequirementID=rm.RequirementID
			where S.RequirementID is null
			and rst.StatusID=1 -- default OPEN status of req.
			And (Rut.TeamLead=@UserID or rut.AccountManager=@UserID)
			order by RM.RequirementID desc

    	SET NOCOUNT OFF;
	END TRY

	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO

