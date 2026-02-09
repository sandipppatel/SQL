CREATE PROCEDURE [Beta_usp_Get_EmployementLeaveDetailsByID]
-- =============================================
-- Author		: Sweta
-- Create date	: 1-4-2020
-- Description	: Get Employment Leave Details By ID
--Parameters	: Exec Beta_usp_Get_EmployementLeaveDetailsByID
-- =============================================
@CompanyID              TINYINT = 1,
@EmployeeLeaveDetailsID INT     = 0
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;
             SELECT [EmploymentLeaveDetailsID],
                    [EmploymentOATxnID],
                    [LeaveTypeID],
                    [StartDate] as LeaveStartDate,
                    [EndDate] as LeaveEndDate
             FROM [dbo].[EmploymentLeaveDetails] WITH (NOLOCK)
		   WHERE EmploymentLeaveDetailsID=@EmployeeLeaveDetailsID
		   ORDER BY CreatedOrModifiedDate DESC
             OPTION(RECOMPILE);
         END TRY
         BEGIN CATCH
             EXEC dbo.Usperrorhandling;
         END CATCH;
     END;

GO

