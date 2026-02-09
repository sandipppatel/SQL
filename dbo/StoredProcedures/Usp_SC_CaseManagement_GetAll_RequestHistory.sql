CREATE PROCEDURE[dbo].[Usp_SC_CaseManagement_GetAll_RequestHistory]  
-- ================================================================================================          
-- Author		: Hrishikesh Nangare       
-- Created on	: 05/06/2025         
-- Description	: Get All Request History    
-- Parameters	: EXEC [Usp_SC_CaseManagement_GetAll_RequestHistory] 2989   
        
-- Update History :-        
 -- Updated By: Hrishikesh Nangare        
 -- Updated On: 14/07/2025       
 -- Description: added ml_parent in join statement to get stage text.       
-- =================================================================================================
@RequestID INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;		

		WITH RankedStatusHistory AS (
			SELECT 
				h.RequestStatusHistoryID,
				h.StatusID,
				ml.[Value] AS StatusText,
				(ISNULL(ml_parent.Value, '') + ' - ' + ISNULL(ml.Value, '')) AS StageStatusText,
				h.CreatedBy,
				um.DisplayUserName AS CreatedByName,
				h.CreatedOn,
				ROW_NUMBER() OVER (PARTITION BY (ISNULL(ml_parent.Value, '') + ' - ' + ISNULL(ml.Value, '')) ORDER BY h.CreatedOn DESC) AS RowNum
			FROM 
				CaseManagementRequestStatusHistory h WITH(NOLOCK)
			LEFT JOIN 
				CaseManagementMasterList ml WITH(NOLOCK)
				ON h.StatusID = ml.MasterListID
			LEFT JOIN 
				CaseManagementMasterList ml_parent WITH (NOLOCK)
				ON ml.ParentMasterListID = ml_parent.MasterListID
			LEFT JOIN 
				UserMaster um WITH(NOLOCK)
				ON h.CreatedBy = um.UserID
			WHERE 
				h.RequestID = @RequestID
		)

		SELECT 
			RequestStatusHistoryID,
			StatusID,
			StatusText,
			StageStatusText,
			CreatedBy,
			CreatedByName,
			CreatedOn
		FROM 
			RankedStatusHistory
		WHERE 
			RowNum = 1
		ORDER BY 
			CreatedOn DESC;

		--SELECT DISTINCT
		--	h.RequestStatusHistoryID,
		--	h.StatusID,
		--	ml.[Value] AS StatusText,
		--	(ISNULL(ml_parent.Value, '') + ' - ' + ISNULL(ml.Value, '')) AS StageStatusText,
		--	h.CreatedBy,
		--	um.DisplayUserName AS CreatedByName,
		--	h.CreatedOn
		--FROM 
		--	CaseManagementRequestStatusHistory h WITH(NOLOCK)
		--LEFT JOIN 
		--	CaseManagementMasterList ml WITH(NOLOCK)
		--	ON h.StatusID = ml.MasterListID
		--LEFT JOIN 
		--	CaseManagementMasterList ml_parent WITH (NOLOCK)
		--	ON ml.ParentMasterListID = ml_parent.MasterListID
		--LEFT JOIN 
		--	UserMaster um WITH(NOLOCK)
		--	ON h.CreatedBy = um.UserID
		--WHERE 
		--	h.RequestID = @RequestID
		--ORDER BY 
		--	h.CreatedOn DESC;

	END  TRY
	BEGIN CATCH
		EXEC uspErrorHandling  
	END CATCH
END

GO

