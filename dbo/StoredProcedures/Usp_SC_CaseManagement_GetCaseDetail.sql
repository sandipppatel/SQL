CREATE PROCEDURE [Usp_SC_CaseManagement_GetCaseDetail]
-- ================================================================================================        
-- Author  : Haresh Kyada        
-- Created on :         
-- Description : Get Case Detail By Request ID      
-- Parameters : EXEC [Usp_SC_CaseManagement_GetCaseDetail] @RequestID=2538   
      
-- Update History :-      
 -- Updated By: Hrishikesh Nangare      
 -- Updated On: 22/05/2024       
 -- Description: Added IF condition         
-- ================================================================================================= 
@RequestID INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;
		IF(@RequestID > 0)
		BEGIN
			SELECT 
				[CaseManagementRequestDetail].RequestDetailID
				,[CaseManagementRequestDetail].RequestID
				,[CaseManagementRequestDetail].[Key]
				,[CaseManagementRequestDetail].[Value]
				,[CaseManagementRequestDetail].CreatedBy
				,[CaseManagementRequestDetail].CreatedOn
				,[CaseManagementRequestDetail].UpdatedBy
				,[CaseManagementRequestDetail].UpdatedOn,
				[CaseManagementRequestTypeControl].[Label] AS FieldName,
				[CaseManagementRequestTypeControl].[Type] AS FieldType
				FROM [CaseManagementRequestDetail] WITH(NOLOCK)
				INNER JOIN [CaseManagementRequestTypeControl] WITH(NOLOCK) ON [CaseManagementRequestTypeControl].RequestTypeControlID = [CaseManagementRequestDetail].[Key]
				Where [CaseManagementRequestDetail].RequestID =  @RequestID
				ORDER BY [CaseManagementRequestTypeControl].SortOrder
		END
	END TRY
    BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH
END

GO

