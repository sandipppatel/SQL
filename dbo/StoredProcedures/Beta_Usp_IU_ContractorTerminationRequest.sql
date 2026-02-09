CREATE PROCEDURE [Beta_Usp_IU_ContractorTerminationRequest]
-- =============================================
-- Author		: Shailesh Desai
-- Create date	: 29-JAN-2019
-- Description	: Insert or update Contractor Termination Request

--Update : Sweta Rana
-- Date : 12-8-2019
-- Added new field @ReasonforTerminationID
     /*
----------------------------------------------------------------------------------------------------        
Update History :-        
----------------------------------------------------------------------------------------------------        
SrNo.     UpdatedDate      UpdatedBy           Description        
1.        Oct 23rd 2024    Drashti Patel       Changed Subject for CAB ID: 10902  
*/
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
@Notes VARCHAR(MAX)=NULL,
@UserID INT=0,
@CompanyID TINYINT = 0,
@ReasonforTerminationID INT=0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT
		DECLARE @Subject VARCHAR(150)
		IF(@ContractorTerminationRequestID=0)
			BEGIN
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
				,CreatedDate
				,CompanyID
				,ReasonforTerminationID)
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
				,@CompanyID
				,@ReasonforTerminationID
				)			
				SET @ID = IDENT_CURRENT('ContractorTerminationRequest')
				SET @Subject = 'Offboarding Request: Contractor #ContractorName# – Requirement #RequirementCode#, #Supplier#';
				--'Contractor #ContractorName#  Off Boarding request for Requirement #RequirementCode#  for client #Supplier#';
				--'Contractor Off Boarding request';
				EXEC Beta_usp_Insert_OffBoardingRequest_Notification_ToUser @EmploymentOATXNID,@ID,@UserID,@CompanyID,@Subject
			END
		ELSE
			BEGIN
					UPDATE [dbo].[ContractorTerminationRequest]
					SET [EmploymentOATXNID] = @EmploymentOATXNID
						,[WorkOrder] = @WorkOrder
						,[OriginalAssignmentEndDate] = @OriginalAssignmentEndDate
						,[ActualAssignmentEndDate] = @ActualAssignmentEndDate
						,[ReasonforTermination] = @ReasonforTermination
						,[IsCandidateNotified] = @IsCandidateNotified
						,[NotifyDate] = @NotifyDate
						,[IsItemsReturned] = @IsItemsReturned
						,[Notes] = @Notes
						,[ModifiedBy] = @UserID
						,[ModifiedDate] = GETDATE()
						,[ReasonforTerminationID] = @ReasonforTerminationID
					WHERE ContractorTerminationRequestID=@ContractorTerminationRequestID
					SET @ID = @ContractorTerminationRequestID
					SET @Subject = 'Contractor Off-boarding update';
				EXEC Beta_usp_Insert_OffBoardingRequest_Notification_ToUser @EmploymentOATXNID,@ID,@UserID,@CompanyID,@Subject
			END		

		SELECT @ID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

