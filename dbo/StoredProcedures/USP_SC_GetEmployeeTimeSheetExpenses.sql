


CREATE PROCEDURE  [USP_SC_GetEmployeeTimeSheetExpenses]
-- =============================================
-- Author		: Sunil Patel
-- Create date	: 16th Dec 2022
-- Description	: Get Timesheet Expense By Candidate
-- Parameters	: Exec [USP_SC_GetEmployeeTimeSheetExpenses] 279
-- =============================================
--DECLARE

@TimesheetID           INT             = 0
--@CandidateID           INT             = 0,
--@RequirementID           INT             = 0
AS
     BEGIN
         BEGIN TRY

			DECLARE @ExpenseMasterID INT = NULL;

			SET  @ExpenseMasterID = (SELECT TOP 1 ExpenseMasterID	from ExpenseMaster WITH (NOLOCK) WHERE QBTimesheetID = @TimesheetID)
			
			SELECT ExpenseMasterID,TotalExpense from ExpenseMaster where ExpenseMasterID = @ExpenseMasterID

			SELECT A.ExpenseDetailID
				,A.ExpenseTypeID
				,A.Comment
				,A.Amount
				,A.CurrencyID
				,CONCAT( CONVERT(VARCHAR(10),A.ExpenseDateFrom,101), '-', CONVERT(VARCHAR(10),A.ExpenseDateTo,101)) AS ExpenseDate
				,B.AttachementID
				,B.AttachmentFileName AS ExpenseFileName 
				,ExpenseMasterID=@ExpenseMasterID 
			FROM ExpenseDetail  A WITH (NOLOCK)
			LEFT JOIN ExpenseFileAttachement B WITH (NOLOCK) ON A.ExpenseDetailID = B.ExpenseDetailID			
			WHERE A.ExpenseMasterID =  @ExpenseMasterID

           
         END TRY
         BEGIN CATCH
             EXEC dbo.Usperrorhandling;			
         END CATCH;
     END;

GO

