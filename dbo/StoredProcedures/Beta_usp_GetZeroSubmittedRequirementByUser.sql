CREATE PROCEDURE [Beta_usp_GetZeroSubmittedRequirementByUser]
	/*  
 Author  : Haresh Kyada  
 Created date: 10-04-2017  
 Description : Get Requirements list of zero submittion.   
  Parameters : Exec [Usp_GetZeroSubmittedRequirementByUser]  
  
--Update History :-  
------------------------------------------------------------------------------------------------------  
--SrNo.                        UpdatedDate                    UpdatedBy                     Description  
--1          24-APR-2024       Shailesh Desai    Added SDMID = @UserID or DSDID = @UserID in  condition  
--2         25-JUN-2024        Srishti Gaur       Added condition for zero submission CABIID:10540 

*/
	@UserID INT = 0
AS
BEGIN
	BEGIN TRY
		SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
		SET NOCOUNT ON;

		--SELECT RM.RequirementID  
		-- ,RM.RequirementCode        
		--FROM RequirementMaster RM WITH(NOLOCK)  
		-- INNER JOIN RequirementStatusTxn RST WITH(NOLOCK)  
		--  ON RST.RequirementID=RM.RequirementID  
		-- INNER JOIN RequirementUserTxn RUT WITH(NOLOCK)  
		--  ON RUT.RequirementID=RM.RequirementID  
		-- LEFT JOIN   
		--  (SELECT requirementID,COUNT(0) AS cnt FROM  Selection S WITH(NOLOCK)   
		--   INNER JOIN SingleSelection SS WITH(NOLOCK)  
		--    ON SS.SelectionID=S.SelectionID  
		--   INNER JOIN MultipleSelection MS WITH(NOLOCK)  
		--    ON MS.SelectionID=S.SelectionID  
		--   Left Join SubmissionTXN ST WITH(NOLOCK)  
		--    on ST.MultipleSelectionID=Ms.MultipleSelectionID  
		--   Left join SubmissionMaster SM WITH(NOLOCK) on SM.SubmissionID=St.SubmissionID  
		--   WHERE ms.ActionTaken=3 and SM.SubmissionStatus =2  
		--   GROUP BY RequirementID  
		--  ) AS S ON s.RequirementID=rm.RequirementID  
		-- where S.RequirementID is null  
		-- and rst.StatusID=1 -- default OPEN status of req.  
		-- --And (Rut.TeamLead=@UserID or rut.AccountManager=@UserID or SDMID = @UserID or DSDID = @UserID)  
		-- order by RM.RequirementID desc  
		SELECT DISTINCT RM.RequirementID
			,RM.RequirementCode
		FROM RequirementMaster RM WITH (NOLOCK)
		INNER JOIN vw_RequirementActionStatus VRAS WITH (NOLOCK) ON VRAS.RequirementID = RM.RequirementID
			AND RM.CompanyID = 1
		INNER JOIN RequirementUserTxn RUT WITH (NOLOCK) ON RUT.RequirementID = RM.RequirementID
		WHERE ((Submission + Shortlisted + Interview + [Offer Received] + [Offer Accepted]) = 0)
			AND (
				(
					Rut.TeamLead = @UserID
					OR rut.AccountManager = @UserID
					OR SDMID = @UserID
					OR DSDID = @UserID
					)
				)
		ORDER BY RM.RequirementID DESC;

		SET NOCOUNT OFF;
	END TRY

	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO

