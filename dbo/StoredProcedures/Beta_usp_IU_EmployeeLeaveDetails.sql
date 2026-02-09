CREATE PROCEDURE [Beta_usp_IU_EmployeeLeaveDetails]
-- =============================================
-- Author		: Sweta Rana
-- Create date	: 1-4-2020
-- Description	: Insert or update Reduced Hours Details
-- Parameters	: 
-- =============================================
@EmployeeLeaveDetailsID INT      = 0,
@EmploymentOAtxnID      INT      = 0,
@LeaveTypeID            INT      = 0,
@LeaveStartDate         DATETIME = NULL,
@LeaveEndDate           DATETIME = NULL,
@CreatedBy              INT      = NULL,
@CreatedDate            DATETIME = NULL,
@CompanyID              TINYINT  = NULL
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;
             DECLARE @ID INT;
             IF(@EmployeeLeaveDetailsID = 0
                OR NOT EXISTS
               (
                   SELECT 1
                   FROM EmploymentLeaveDetails
                   WHERE EmploymentLeaveDetailsID = @EmployeeLeaveDetailsID
               ))
                 BEGIN
                     INSERT INTO [dbo].[EmploymentLeaveDetails]
                     ([EmploymentOATxnID],
                      [LeaveTypeID],
                      [StartDate],
                      [EndDate],
                      [CreatedOrModifiedDate],
                      [CreatedBy],
                      [CompanyID]
                     )
                     VALUES
                     (@EmploymentOAtxnID,
                      @LeaveTypeID,
                      @LeaveStartDate,
                      @LeaveEndDate,
                      GETDATE(),
                      @CreatedBy,
                      @CompanyID
                     );
                     SET @ID = IDENT_CURRENT('EmploymentLeaveDetails');
                 END;
             ELSE
                 BEGIN
                     UPDATE [dbo].[EmploymentLeaveDetails]
                       SET
                           [EmploymentOATxnID] = @EmploymentOAtxnID,
                           [LeaveTypeID] = @LeaveTypeID,
                           [StartDate] = @LeaveStartDate,
                           [EndDate] = @LeaveEndDate,
                           [CreatedOrModifiedDate] = GETDATE(),
                           [CreatedBy] = @CreatedBy
                     WHERE EmploymentLeaveDetailsID = @EmployeeLeaveDetailsID
                           AND CompanyID = @CompanyID;
                     SET @ID = @EmployeeLeaveDetailsID;
                 END;
             SELECT @ID;
         END TRY
         BEGIN CATCH
             EXEC dbo.Usperrorhandling;
         END CATCH;
     END;

GO

