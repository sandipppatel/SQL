
CREATE PROCEDURE [Usp_IU_ContractorTerminationRequest]
-- =============================================
-- Author		: Haresh Kyada
-- Create date	: 30-04-2018
-- Description	: Insert or update Contractor Termination Request
-- =============================================
@ContractorTerminationRequestID INT =0,
@EmploymentOATXNID INT=0,
@WorkOrder VARCHAR(50)=NULL,
@OriginalAssignmentEndDate DATETIME=NULL,
@ActualAssignmentEndDate DATETIME=NULL,
@ReasonforTermination VARCHAR(500)=NULL,
@IsCandidateNotified BIT=0,
@NotifyDate DATETIME=NULL,
@IsItemsReturned BIT=0,
@Notes VARCHAR(500)=NULL,
@UserID INT=0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT
			
			INSERT INTO ContractorTerminationRequest(
			EmploymentOATXNID
			,WorkOrder
			,OriginalAssignmentEndDate
			,ActualAssignmentEndDate
			,ReasonforTermination
			,IsCandidateNotified
			,NotifyDate
			,IsItemsReturned
			,Notes
			,CreatedBy
			,CreatedDate)
		VALUES(@EmploymentOATXNID
			,@WorkOrder
			,@OriginalAssignmentEndDate
			,@ActualAssignmentEndDate
			,@ReasonforTermination
			,@IsCandidateNotified
			,@NotifyDate
			,@IsItemsReturned
			,@Notes
			,@UserID
			,GETDATE()
		)			
		SET @ID = IDENT_CURRENT('ContractorTerminationRequest')
		SELECT @ID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

