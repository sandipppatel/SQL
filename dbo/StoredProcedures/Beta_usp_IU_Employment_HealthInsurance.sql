CREATE PROCEDURE [Beta_usp_IU_Employment_HealthInsurance]
-- =============================================
-- Author		: Haresh Kyada
-- Create date	: 02/24/2019
-- Description	: Insert Employment Health Insurance for individual Employee
-- Parameters	: Exec [Beta_usp_IU_Employment_HealthInsurance] @EmploymentHealthInsuranceID=1
--================================================
    @EmploymentHealthInsuranceID INT  = 0,
    @EmploymentOATXNID  INT  = 0 ,
	@InsuranceTypeID INT  = 0 ,
    @HealthInsuranceID INT  = 0 ,
    @IsInsured BIT = 0 ,
    @HealthInsuranceCoverageTypeID TINYINT = 0,
    @StartDate DATE = NULL ,
    @EndDate DATE = NULL ,
    @Comments VARCHAR(MAX) = NULL,    
    @MembershipID  VARCHAR(50) = NULL,
	@CostToCompany NUMERIC(6,2) = NULL,
	@OutOfPocket NUMERIC(6,2) = NULL,
	@CostToCompanyRateTypeID INT  = NULL,
	@OutOfPocketRateTypeID INT = NULL,
	@CreatedOrModifiedBy INT = 0,      
	@CompanyID TINYINT=0
AS
BEGIN
	BEGIN TRY
		---SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
		SET NOCOUNT ON
		DECLARE @ID INT = 0		
		IF (@EmploymentHealthInsuranceID = 0 OR 
			NOT EXISTS (SELECT 1 FROM EmploymentHealthInsurance WITH(NOLOCK) 
						WHERE [EmploymentHealthInsuranceID] = @EmploymentHealthInsuranceID 
							AND CompanyID=@CompanyID
			))
			BEGIN							
				INSERT INTO [dbo].[EmploymentHealthInsurance]
					([EmploymentOATXNID]
					,[HealthInsuranceID]
					,[IsInsured]
					,[HealthInsuranceCoverageTypeID]
					,[StartDate]
					,[EndDate]
					,[CreatedBy]
					,[CreatedDate]
					,[CompanyID]
					,[InsuranceTypeID] )
				VALUES
					(@EmploymentOATXNID 
					,@HealthInsuranceID 
					,@IsInsured 
					,@HealthInsuranceCoverageTypeID 
					,@StartDate 
					,@EndDate 
					,@CreatedOrModifiedBy
					,GETDATE()
					,@CompanyID
					,@InsuranceTypeID)

				SET @ID = IDENT_CURRENT('EmploymentHealthInsurance')	
			END	
		ELSE
			BEGIN				
				UPDATE [dbo].EmploymentHealthInsurance 
					SET	EmploymentOATXNID=@EmploymentOATXNID
					,HealthInsuranceID=@HealthInsuranceID 
					,IsInsured=@IsInsured 
					,HealthInsuranceCoverageTypeID=@HealthInsuranceCoverageTypeID 
					,StartDate=@StartDate 
					,EndDate=@EndDate 
					,[ModifiedBy]=@CreatedOrModifiedBy
					,[ModifiedDate]=GETDATE()
					,InsuranceTypeID = @InsuranceTypeID
				WHERE [EmploymentHealthInsuranceID] = @EmploymentHealthInsuranceID 
					AND CompanyID=@CompanyID
				SET @ID = @EmploymentHealthInsuranceID
			END			 
			 
		IF (@ID <> 0)
			BEGIN			
				--Comment
				IF (@Comments  IS NOT NULL and @Comments <> '')
					BEGIN
						IF NOT EXISTS (SELECT 1 FROM EmploymentHealthInsuranceComment WITH(NOLOCK)
							WHERE EmploymentHealthInsuranceID = @ID AND CompanyID=@CompanyID)
							BEGIN
								INSERT INTO [dbo].[EmploymentHealthInsuranceComment]
									(EmploymentHealthInsuranceID
									,Comments
									,[CreatedBy]
									,[CreatedDate]
									,CompanyID)
								VALUES
									(@ID
									,@Comments
									,@CreatedOrModifiedBy
									,GETDATE()
									,@CompanyID)
							END	
						ELSE
							BEGIN				
								UPDATE [dbo].EmploymentHealthInsuranceComment 
								SET	EmploymentHealthInsuranceID=@ID
									,Comments=@Comments
									,ModifiedBy=@CreatedOrModifiedBy
									,ModifiedDate=GETDATE()
								WHERE EmploymentHealthInsuranceID = @ID AND CompanyID=@CompanyID
							END					
						END
				ELSE
					BEGIN
						DELETE FROM [dbo].EmploymentHealthInsuranceComment WHERE EmploymentHealthInsuranceID=@ID AND CompanyID=@CompanyID	
					END
					
				--ENd of Comment

				--MembershipID
				IF (@MembershipID  IS NOT NULL and @MembershipID <> '')
					BEGIN
						IF NOT EXISTS (SELECT 1 FROM EmploymentHealthInsuranceMembership WITH(NOLOCK)
										WHERE EmploymentHealthInsuranceID = @ID AND CompanyID=@CompanyID)
							BEGIN
								INSERT INTO [dbo].[EmploymentHealthInsuranceMembership]
									(EmploymentHealthInsuranceID
									,MembershipID
									,CreatedBy
									,CreatedDate
									,CompanyID)
								VALUES
									(@ID
									,@MembershipID
									,@CreatedOrModifiedBy
									,GETDATE()
									,@CompanyID)
							END	
						ELSE
							BEGIN				
								UPDATE [dbo].EmploymentHealthInsuranceMembership 
									SET	EmploymentHealthInsuranceID=@ID
										,MembershipID=@MembershipID
										,ModifiedBy=@CreatedOrModifiedBy
										,ModifiedDate=GETDATE()
									WHERE EmploymentHealthInsuranceID = @ID AND CompanyID=@CompanyID
							END
					END
				ELSE
					BEGIN
						DELETE FROM [dbo].EmploymentHealthInsuranceMembership WHERE EmploymentHealthInsuranceID = @ID AND CompanyID=@CompanyID
					END

				
				--Health insurance Cost 
				IF (@CostToCompany  IS NOT NULL  OR @OutOfPocket IS NOT NULL)
					BEGIN
						IF NOT EXISTS (SELECT 1 FROM EmploymentHealthInsuranceCost WITH(NOLOCK)
								WHERE EmploymentHealthInsuranceID = @ID AND CompanyID=@CompanyID)
							BEGIN
								INSERT INTO [dbo].[EmploymentHealthInsuranceCost]
									(EmploymentHealthInsuranceID
									,CostToCompany
									,OutOfPocket
									,CostToCompanyRateTypeID
									,OutOfPocketRateTypeID
									,CreatedBy
									,CreatedDate
									,CompanyID)
								VALUES
									(@ID
									,@CostToCompany
									,@OutOfPocket
									,@CostToCompanyRateTypeID
									,@OutOfPocketRateTypeID
									,@CreatedOrModifiedBy
									,GETDATE()
									,@CompanyID)
							END	
						ELSE
							BEGIN				
								UPDATE [dbo].EmploymentHealthInsuranceCost 
									SET	EmploymentHealthInsuranceID=@ID
									,CostToCompany=@CostToCompany
									,OutOfPocket=@OutOfPocket
									,CostToCompanyRateTypeID=@CostToCompanyRateTypeID
									,OutOfPocketRateTypeID = @OutOfPocketRateTypeID
									,ModifiedBy=@CreatedOrModifiedBy
									,ModifiedDate=GETDATE()
								WHERE EmploymentHealthInsuranceID = @ID AND CompanyID=@CompanyID
							END					
					END
				ELSE
					BEGIN
						DELETE FROM [dbo].EmploymentHealthInsuranceCost WHERE EmploymentHealthInsuranceID = @ID AND CompanyID=@CompanyID
					END
				--end of cost					
				END
		SET NOCOUNT OFF
	END TRY
	BEGIN CATCH
		EXEC uspErrorHandling
		--SELECT 0;
	END CATCH;
END

GO

