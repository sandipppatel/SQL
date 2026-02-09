CREATE PROCEDURE [Beta_usp_Get_EmployementReducedHoursDetailsByID]
-- =============================================
-- Author		: Sweta
-- Create date	: 1-4-2020
-- Description	: Get Employment Leave Details By ID
--Parameters	: Exec Beta_usp_Get_EmployementReducedHoursDetailsByID
-- =============================================
@CompanyID                       TINYINT = 1,
@EmploymentReducedHoursDetailsID INT     = 0
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;
             SELECT [EmployeeReducedHoursDetailsID],
                    [EmploymentOATxnID],
                    [ReducedHours],
                    [ReducedHoursStartDate],
                    [ReducedHoursEndDate]
             FROM [dbo].[EmploymentReducedHoursDetails] WITH(NOLOCK)
             WHERE EmployeeReducedHoursDetailsID = @EmploymentReducedHoursDetailsID
		   AND CompanyID=@CompanyID
		   ORDER BY CreatedOrModifiedDate DESC
             OPTION(RECOMPILE);
         END TRY
         BEGIN CATCH
             EXEC dbo.Usperrorhandling;
         END CATCH;
     END;

GO

