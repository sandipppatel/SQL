 CREATE PROCEDURE [Beta_usp_Delete_Employment_HealthInsurance]
-- =============================================
-- Author		: Haresh Kyada
-- Create date	: 02/24/2019
-- Description	: Delete Employee Health Insurance Details
--Parameters	: Exec [Beta_usp_Delete_Employment_HealthInsurance] @EmploymentHealthInsuranceID=1	
-- =============================================
 @EmploymentHealthInsuranceID INT = 0,
 @CompanyID  TINYINT =0
AS
BEGIN
	BEGIN TRY
		---DELETING CHILD TABLE---
		DECLARE @EHIMemberShipID INT = 0

		SELECT TOP 1 @EHIMemberShipID = EHealthInsuranceMembershipID 
		FROM EmploymentHealthInsuranceMembership WITH (NOLOCK)
			WHERE EmploymentHealthInsuranceID = @EmploymentHealthInsuranceID	
			 AND CompanyID = @CompanyID	
		
		
		DELETE FROM EmploymentHealthInsuranceMembership WHERE EHealthInsuranceMembershipID = @EHIMemberShipID AND CompanyID=@CompanyID
		---------------------------

		---DELETING CHILD TABLE---
		DECLARE @EHICommentID INT = 0

		SELECT TOP 1 @EHICommentID = EHealthInsuranceCommentID
		FROM EmploymentHealthInsuranceComment WITH (NOLOCK)
		WHERE EmploymentHealthInsuranceID = @EmploymentHealthInsuranceID	
			 AND CompanyID = @CompanyID	
		
		DELETE FROM EmploymentHealthInsuranceComment WHERE EHealthInsuranceCommentID = @EHICommentID AND CompanyID=@CompanyID
		---------------------------

		---DELETING CHILD TABLE---
		DECLARE @EHICostID INT = 0

		SELECT TOP 1 @EHICostID = EHealthInsuranceCostID
		FROM EmploymentHealthInsuranceCost WITH (NOLOCK)
		WHERE EmploymentHealthInsuranceID = @EmploymentHealthInsuranceID	
			 AND CompanyID = @CompanyID	
		
		DELETE FROM EmploymentHealthInsuranceCost 
			WHERE EHealthInsuranceCostID = @EHICostID AND CompanyID=@CompanyID
		---------------------------
		
		DELETE FROM EmploymentHealthInsurance WHERE EmploymentHealthInsuranceID = @EmploymentHealthInsuranceID
		AND CompanyID=@CompanyID

	END TRY       
		  BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
		END CATCH;
END

GO

