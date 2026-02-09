


CREATE PROCEDURE  [Usp_SC_JobSeeker_Delete_TimeSheetExpensesAttachment]
-- =============================================
-- Author		: Haresh Kyada
-- Create date	: 18th APR 2023
-- Description	: delete Timesheet Expense By Candidate
-- Parameters	: Exec [Usp_SC_JobSeeker_Delete_TimeSheetExpensesAttachment] 
-- =============================================
@AttachmentID INT=0
AS
     BEGIN
         BEGIN TRY
           
			DELETE FROM ExpenseFileAttachement WHERE AttachementID=@AttachmentID
			SELECT 1;
            
			SET NOCOUNT OFF;
         END TRY
         BEGIN CATCH
             EXEC dbo.Usperrorhandling;
			 SELECT 0;
         END CATCH;
     END;

GO

