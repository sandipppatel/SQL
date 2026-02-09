CREATE PROCEDURE [Beta_usp_IU_InsurancePlan]
	-- =============================================
	-- Author		: Shailesh Desai
	-- Create date	: 21-12-2020
	-- Description	: Insert or update InsurancePlan for individual 
	-- Parameters	: Exec [Beta_usp_IU_InsurancePlan] 1,N'Contingent'
	-- =============================================
		@InsurancePlanID INT = 0
		,@InsuranceTypeID INT = 0
		,@HealthInsuranceID INT = 0
		,@PriceOne decimal(18,2) = 0
		,@PriceTwo decimal(18,2) = 0
		,@PriceThree decimal(18,2) = 0
		,@PriceFour decimal(18,2) = 0
		,@PayRateTypeID INT = 0
		,@Year INT = 0
		,@Description varchar(500) = 0
		,@CreatedOrModifiedBy INT = 0
		,@ConsultantType INT = 0
		,@EmploymentType INT=0
		,@CompanyID TINYINT=NULL
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT		

			IF (NOT EXISTS (
						SELECT 1
						FROM InsurancePlan
						WHERE InsuranceTypeID = @InsuranceTypeID AND HealthInsuranceID = @HealthInsuranceID AND Year=@Year
						AND ConsultantType=@ConsultantType
						AND EmploymentType=@EmploymentType 
						)
					)
			BEGIN
				INSERT INTO InsurancePlan(				
				 InsuranceTypeID
				,HealthInsuranceID
				,HealthInsuranceCoverageTypeID
				,Price
				,PayRateTypeID
				,Year
				,Description
				,CompanyID
				,CreatedBy
				,CreatedDate
				,ConsultantType
				,EmploymentType
				)
				VALUES(
				@InsuranceTypeID
				,@HealthInsuranceID
				,1
				,@PriceOne
				,@PayRateTypeID
				,@Year
				,@Description
				,@CompanyID
				,@CreatedOrModifiedBy
				,GETDATE()
				,@ConsultantType
				,@EmploymentType
				)	
				INSERT INTO InsurancePlan(				
				 InsuranceTypeID
				,HealthInsuranceID
				,HealthInsuranceCoverageTypeID
				,Price
				,PayRateTypeID
				,Year
				,Description
				,CompanyID
				,CreatedBy
				,CreatedDate
				,ConsultantType
				,EmploymentType
				)
				VALUES(
				@InsuranceTypeID
				,@HealthInsuranceID
				,2
				,@PriceTwo
				,@PayRateTypeID
				,@Year
				,@Description
				,@CompanyID
				,@CreatedOrModifiedBy
				,GETDATE()
				,@ConsultantType
				,@EmploymentType
				
				)
				INSERT INTO InsurancePlan(				
				 InsuranceTypeID
				,HealthInsuranceID
				,HealthInsuranceCoverageTypeID
				,Price
				,PayRateTypeID
				,Year
				,Description
				,CompanyID
				,CreatedBy
				,CreatedDate
				,ConsultantType
				,EmploymentType
				)
				VALUES(
				@InsuranceTypeID
				,@HealthInsuranceID
				,3
				,@PriceThree
				,@PayRateTypeID
				,@Year
				,@Description
				,@CompanyID
				,@CreatedOrModifiedBy
				,GETDATE()
				,@ConsultantType
				,@EmploymentType
				)	
				
				INSERT INTO InsurancePlan(				
				 InsuranceTypeID
				,HealthInsuranceID
				,HealthInsuranceCoverageTypeID
				,Price
				,PayRateTypeID
				,Year
				,Description
				,CompanyID
				,CreatedBy
				,CreatedDate
				,ConsultantType
				,EmploymentType
				
				)
				VALUES(
				@InsuranceTypeID
				,@HealthInsuranceID
				,4
				,@PriceFour
				,@PayRateTypeID
				,@Year
				,@Description
				,@CompanyID
				,@CreatedOrModifiedBy
				,GETDATE()
				,@ConsultantType
				,@EmploymentType
				)	

				-- Insurance Plan Txn for Log
				INSERT INTO InsurancePlanTxn(InsuranceTypeID,HealthInsuranceID,HealthInsuranceCoverageTypeID,Price,PayRateTypeID,Year,Description,CompanyID,CreatedBy,CreatedDate)
				VALUES(@InsuranceTypeID,@HealthInsuranceID,1,@PriceOne,@PayRateTypeID,@Year,@Description,@CompanyID,@CreatedOrModifiedBy,GETDATE())	
				
				INSERT INTO InsurancePlanTxn(InsuranceTypeID,HealthInsuranceID,HealthInsuranceCoverageTypeID,Price,PayRateTypeID,Year,Description,CompanyID,CreatedBy,CreatedDate)
				VALUES(@InsuranceTypeID,@HealthInsuranceID,2,@PriceTwo,@PayRateTypeID,@Year,@Description,@CompanyID,@CreatedOrModifiedBy,GETDATE())
				
				INSERT INTO InsurancePlanTxn(InsuranceTypeID,HealthInsuranceID,HealthInsuranceCoverageTypeID,Price,PayRateTypeID,Year,Description,CompanyID,CreatedBy,CreatedDate)
				VALUES(@InsuranceTypeID,@HealthInsuranceID,3,@PriceThree,@PayRateTypeID,@Year,@Description,@CompanyID,@CreatedOrModifiedBy,GETDATE())	
				
				INSERT INTO InsurancePlanTxn(InsuranceTypeID,HealthInsuranceID,HealthInsuranceCoverageTypeID,Price,PayRateTypeID,Year,Description,CompanyID,CreatedBy,CreatedDate)
				VALUES(@InsuranceTypeID,@HealthInsuranceID,4,@PriceFour,@PayRateTypeID,@Year,@Description,@CompanyID,@CreatedOrModifiedBy,GETDATE())	

				SET @ID = IDENT_CURRENT('InsurancePlan')
			END
			ELSE
				BEGIN
					UPDATE [dbo].InsurancePlan
					SET HealthInsuranceID = @HealthInsuranceID,						
						Price = @PriceOne,
						PayRateTypeID = @PayRateTypeID,
						Year = @Year,
						Description = @Description,
						ModifiedBy = @CreatedOrModifiedBy,
						ModifiedDate = GETDATE(),
						ConsultantType=@ConsultantType,
						EmploymentType=@EmploymentType
					WHERE InsuranceTypeID = @InsuranceTypeID AND HealthInsuranceCoverageTypeID = 1 AND HealthInsuranceID = @HealthInsuranceID
						AND year=@year
					UPDATE [dbo].InsurancePlan
					SET HealthInsuranceID = @HealthInsuranceID,						
						Price = @PriceTwo,
						PayRateTypeID = @PayRateTypeID,
						Year = @Year,
						Description = @Description,
						ModifiedBy = @CreatedOrModifiedBy,
						ModifiedDate = GETDATE(),
						ConsultantType=@ConsultantType,
						EmploymentType=@EmploymentType
					WHERE InsuranceTypeID = @InsuranceTypeID AND HealthInsuranceCoverageTypeID = 2 AND HealthInsuranceID = @HealthInsuranceID
						AND year=@year
					UPDATE [dbo].InsurancePlan
					SET HealthInsuranceID = @HealthInsuranceID,						
						Price = @PriceThree,
						PayRateTypeID = @PayRateTypeID,
						Year = @Year,
						Description = @Description,
						ModifiedBy = @CreatedOrModifiedBy,
						ModifiedDate = GETDATE(),
						ConsultantType=@ConsultantType,
						EmploymentType=@EmploymentType
					WHERE InsuranceTypeID = @InsuranceTypeID AND HealthInsuranceCoverageTypeID = 3 AND HealthInsuranceID = @HealthInsuranceID
						AND year=@year

					UPDATE [dbo].InsurancePlan
					SET HealthInsuranceID = @HealthInsuranceID,						
						Price = @PriceFour,
						PayRateTypeID = @PayRateTypeID,
						Year = @Year,
						Description = @Description,
						ModifiedBy = @CreatedOrModifiedBy,
						ModifiedDate = GETDATE(),
						ConsultantType=@ConsultantType,
						EmploymentType=@EmploymentType
					WHERE InsuranceTypeID = @InsuranceTypeID AND HealthInsuranceCoverageTypeID = 4 AND HealthInsuranceID = @HealthInsuranceID
						AND year=@year

					-- Insurance Plan Txn for Log
				INSERT INTO InsurancePlanTxn(InsuranceTypeID,HealthInsuranceID,HealthInsuranceCoverageTypeID,Price,PayRateTypeID,Year,Description,CompanyID,CreatedBy,CreatedDate)
				VALUES(@InsuranceTypeID,@HealthInsuranceID,1,@PriceOne,@PayRateTypeID,@Year,@Description,@CompanyID,@CreatedOrModifiedBy,GETDATE())	
				
				INSERT INTO InsurancePlanTxn(InsuranceTypeID,HealthInsuranceID,HealthInsuranceCoverageTypeID,Price,PayRateTypeID,Year,Description,CompanyID,CreatedBy,CreatedDate)
				VALUES(@InsuranceTypeID,@HealthInsuranceID,2,@PriceTwo,@PayRateTypeID,@Year,@Description,@CompanyID,@CreatedOrModifiedBy,GETDATE())
				
				INSERT INTO InsurancePlanTxn(InsuranceTypeID,HealthInsuranceID,HealthInsuranceCoverageTypeID,Price,PayRateTypeID,Year,Description,CompanyID,CreatedBy,CreatedDate)
				VALUES(@InsuranceTypeID,@HealthInsuranceID,3,@PriceThree,@PayRateTypeID,@Year,@Description,@CompanyID,@CreatedOrModifiedBy,GETDATE())	
				
				INSERT INTO InsurancePlanTxn(InsuranceTypeID,HealthInsuranceID,HealthInsuranceCoverageTypeID,Price,PayRateTypeID,Year,Description,CompanyID,CreatedBy,CreatedDate)
				VALUES(@InsuranceTypeID,@HealthInsuranceID,4,@PriceFour,@PayRateTypeID,@Year,@Description,@CompanyID,@CreatedOrModifiedBy,GETDATE())	


					SET @ID = @InsuranceTypeID
				END
		
		SELECT @ID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

