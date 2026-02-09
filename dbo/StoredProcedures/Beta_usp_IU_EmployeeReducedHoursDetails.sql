CREATE PROCEDURE [Beta_usp_IU_EmployeeReducedHoursDetails]
-- =============================================
-- Author		: Sweta Rana
-- Create date	: 1-4-2020
-- Description	: Insert or update Reduced Hours Details
-- Parameters	: 
-- =============================================
@EmployeeReducedHoursDetailsID INT            = 0,
@EmploymentOAtxnID             INT            = 0,
@ReducedHours                  DECIMAL(18, 2)  = 0.00,
@ReducedHoursStartDate         DATETIME       = NULL,
@ReducedHoursEndDate           DATETIME       = NULL,
@CreatedBy                     INT            = NULL,
@CreatedDate                   DATETIME       = NULL,
@CompanyID                     TINYINT        = NULL
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;
             DECLARE @ID INT;
             IF(@EmployeeReducedHoursDetailsID = 0
                OR NOT EXISTS
               (
                   SELECT 1
                   FROM EmploymentReducedHoursDetails
                   WHERE EmployeeReducedHoursDetailsID = @EmployeeReducedHoursDetailsID
               ))
                 BEGIN
                     INSERT INTO [dbo].[EmploymentReducedHoursDetails]
                     ([EmploymentOATxnID],
                      [ReducedHours],
                      [ReducedHoursStartDate],
                      [ReducedHoursEndDate],
                      [CreatedOrModifiedBy],
                      [CreatedOrModifiedDate],
                      [CompanyID]
                     )
                     VALUES
                     (@EmploymentOAtxnID,
                      @ReducedHours,
                      @ReducedHoursStartDate,
                      @ReducedHoursEndDate,
                      @CreatedBy,
                      GETDATE(),
                      @CompanyID
                     );
                     SET @ID = IDENT_CURRENT('EmploymentReducedHoursDetails');
                 END;
             ELSE
                 BEGIN
                     UPDATE [dbo].[EmploymentReducedHoursDetails]
                       SET
                           [EmploymentOATxnID] = @EmploymentOAtxnID,
                           [ReducedHours] = @ReducedHours,
                           [ReducedHoursStartDate] = @ReducedHoursStartDate,
                           [ReducedHoursEndDate] = @ReducedHoursEndDate,
                           [CreatedOrModifiedBy] = @CreatedBy,
                           [CreatedOrModifiedDate] = GETDATE()
                     WHERE EmployeeReducedHoursDetailsID = @EmployeeReducedHoursDetailsID
                           AND CompanyID = @CompanyID;
                     SET @ID = @EmployeeReducedHoursDetailsID;
                 END;
             SELECT @ID;
         END TRY
         BEGIN CATCH
             EXEC dbo.Usperrorhandling;
         END CATCH;
     END;

GO

