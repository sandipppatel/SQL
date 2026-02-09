


CREATE PROCEDURE [Usp_Delete_EmploymentHealthInsurance]
-- =============================================
-- Author		: Nehal T
-- Create date	: 03-31-2017
-- Description	: DELETE  EmploymentHealthInsurance
-- Parameters	: Exec [Usp_Delete_EmploymentHealthInsurance] 6,2224
						/*Parameters will pass soon*/
-- =============================================
 
-- Parameters for EmploymentHealthInsurance Table
 @EmploymentHealthInsuranceID INT = 0,
 @EmploymentOATXNID  INT =0
AS
BEGIN
	BEGIN TRY
		---DELETING CHILD TABLE---
		DECLARE @EHealthInsuranceMembershipID INT = 0
		DECLARE @EHIMemberShipID INT = 0

		SELECT TOP 1 @EHIMemberShipID = EHealthInsuranceMembershipID 
		FROM EmploymentHealthInsuranceMembership WITH (NOLOCK)
		WHERE EmploymentHealthInsuranceID = @EmploymentHealthInsuranceID		
		SET @EHealthInsuranceMembershipID = @EHIMemberShipID			
		DELETE FROM EmploymentHealthInsuranceMembership WHERE EHealthInsuranceMembershipID = @EHealthInsuranceMembershipID
		---------------------------

		---DELETING CHILD TABLE---
		DECLARE @EHealthInsuranceCommentID INT = 0
		DECLARE @EHICommentID INT = 0

		SELECT TOP 1 @EHICommentID = EHealthInsuranceCommentID
		FROM EmploymentHealthInsuranceComment WITH (NOLOCK)
		WHERE EmploymentHealthInsuranceID = @EmploymentHealthInsuranceID	
		SET @EHealthInsuranceCommentID = @EHICommentID			
		DELETE FROM EmploymentHealthInsuranceComment WHERE EHealthInsuranceCommentID = @EHealthInsuranceCommentID
		---------------------------

		---DELETING CHILD TABLE---
		DECLARE @EHealthInsuranceCostID INT = 0
		DECLARE @EHICostID INT = 0

		SELECT TOP 1 @EHICostID = EHealthInsuranceCostID
		FROM EmploymentHealthInsuranceCost WITH (NOLOCK)
		WHERE EmploymentHealthInsuranceID = @EmploymentHealthInsuranceID	
		SET @EHealthInsuranceCostID = @EHICostID			
		DELETE FROM EmploymentHealthInsuranceCost WHERE EHealthInsuranceCostID = @EHealthInsuranceCostID
		---------------------------
		
		DELETE FROM EmploymentHealthInsurance Where EmploymentHealthInsuranceID = @EmploymentHealthInsuranceID

		exec Usp_GetAll_EmploymentHealthInsuranceByOATXN @EmploymentOATXNID
		
	END TRY       
		  BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
		END CATCH;
END

GO

