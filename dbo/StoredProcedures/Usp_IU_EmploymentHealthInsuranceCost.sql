


CREATE PROCEDURE [Usp_IU_EmploymentHealthInsuranceCost]
--================================================
--	Author		: Nehal Thakkar
--	Created On	: 04/19/2017
--	Description	: [Usp_IU_EmploymentHealthInsuranceCost]
--	Parameters	: EXEC Usp_IU_EmploymentHealthInsuranceCost 0, 3, 53, 56, 2, 2, 1078			
--================================================
	@EHealthInsuranceCostID int = 0
	,@EmploymentHealthInsuranceID int = 0
	,@CostToCompany numeric(6,2) = NULL
	,@OutOfPocket numeric(6,2) = NULL
	,@CostToCompanyRateTypeID int = NULL
	,@OutOfPocketRateTypeID int = NULL
	,@CreatedOrModifiedBy INT = 0
AS
BEGIN
	BEGIN TRY
		---SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
		SET NOCOUNT ON
		DECLARE @ID INT
		
		IF (@CostToCompany  IS NOT NULL and @CostToCompany <> 0.00) or (@OutOfPocket IS NOT NULL and @OutOfPocket <> 0.00)
			BEGIN
				IF (@EHealthInsuranceCostID = 0 or NOT EXISTS (SELECT 1 
																			FROM EmploymentHealthInsuranceCost 
																			WHERE EHealthInsuranceCostID = @EHealthInsuranceCostID))
						BEGIN
							INSERT INTO [dbo].[EmploymentHealthInsuranceCost]
									  (EmploymentHealthInsuranceID
									  ,CostToCompany
									  ,OutOfPocket
									  ,CostToCompanyRateTypeID
									  ,OutOfPocketRateTypeID
									  ,[CreatedBy]
									  ,[CreatedDate])
								 VALUES
									  (@EmploymentHealthInsuranceID
									  ,@CostToCompany
									  ,@OutOfPocket
									  ,@CostToCompanyRateTypeID
									  ,@OutOfPocketRateTypeID
									  ,@CreatedOrModifiedBy
									  ,GETDATE())

							SET @ID = IDENT_CURRENT('EmploymentHealthInsuranceCost')	
						END	
					ELSE
						BEGIN				
							UPDATE [dbo].EmploymentHealthInsuranceCost 
								SET	EmploymentHealthInsuranceID  =   @EmploymentHealthInsuranceID
								 ,CostToCompany		    =   @CostToCompany
								 ,OutOfPocket			=	@OutOfPocket
								 ,CostToCompanyRateTypeID = @CostToCompanyRateTypeID
								 ,OutOfPocketRateTypeID = @OutOfPocketRateTypeID
								 ,[ModifiedBy]		    =   @CreatedOrModifiedBy
								 ,[ModifiedDate]	    =   GETDATE()
								WHERE EHealthInsuranceCostID = @EHealthInsuranceCostID

							SET @ID = @EHealthInsuranceCostID
						END
					
			END
		ELSE
			BEGIN
				DELETE FROM [dbo].EmploymentHealthInsuranceCost WHERE EHealthInsuranceCostID = @EHealthInsuranceCostID	
			END

		
	--SELECT @ID;					
		
SET NOCOUNT OFF
	END TRY
	BEGIN CATCH
		EXEC uspErrorHandling
		--SELECT 0;
	END CATCH;
END

GO

