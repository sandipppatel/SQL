


CREATE PROCEDURE [usp_IU_EmploymentHealthInsurance]
--================================================
--	Author		: SANDIP PATEL	 
--	Created On	: 28/3/2017
--	Description	: [Usp_IU_EmploymentHealthInsurance]
--	Parameters	: EXEC Usp_IU_EmploymentHealthInsurance 0, 2224, 1, true, 1, '04/04/2017', '04/30/2016', 1078, 'TEST Comment', 'MAMODDKDFJ123325'			
--================================================
    @EmploymentHealthInsuranceID int = 0,
    @EmploymentOATXNID  int = 0 ,
    @HealthInsuranceID int = 0 ,
    @IsInsured bit = 0 ,
    @HealthInsuranceCoverageTypeID tinyint = 0,
    @StartDate date = NULL ,
    @EndDate date = NULL ,
    @CreatedOrModifiedBy int = 0,      
    @Comments varchar(MAX) = '',    
    @MembershipID  varchar(50) = '',
	@CostToCompany numeric(6,2) = NULL,
	@OutOfPocket numeric(6,2) = NULL,
	@CostToCompanyRateTypeID int = NULL,
	@OutOfPocketRateTypeID int = NULL
AS
BEGIN
	BEGIN TRY
		---SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
		SET NOCOUNT ON
		DECLARE @ID INT = 0		
		IF (@EmploymentHealthInsuranceID = 0 OR NOT EXISTS (SELECT 1 
															FROM EmploymentHealthInsurance WITH(NOLOCK) 
															WHERE [EmploymentHealthInsuranceID] = @EmploymentHealthInsuranceID 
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
					,[CreatedDate] )
				VALUES
					(@EmploymentOATXNID 
					,@HealthInsuranceID 
					,@IsInsured 
					,@HealthInsuranceCoverageTypeID 
					,@StartDate 
					,@EndDate 
					,@CreatedOrModifiedBy
					,GETDATE())

				SET @ID = IDENT_CURRENT('EmploymentHealthInsurance')	
			END	
		ELSE
			BEGIN				
				UPDATE [dbo].EmploymentHealthInsurance 
				SET	EmploymentOATXNID	    =   @EmploymentOATXNID
					,HealthInsuranceID	    =   @HealthInsuranceID 
					,IsInsured		    =   @IsInsured 
					,HealthInsuranceCoverageTypeID = @HealthInsuranceCoverageTypeID 
					,StartDate 		    =   @StartDate 
					,EndDate 			    =   @EndDate 
					,[ModifiedBy]		    =   @CreatedOrModifiedBy
					,[ModifiedDate]	    =   GETDATE()
				WHERE [EmploymentHealthInsuranceID] = @EmploymentHealthInsuranceID 
				
				SET @ID = @EmploymentHealthInsuranceID
			END			 
			 
			 IF (@ID <> 0)
				BEGIN					
					DECLARE @EHealthInsuranceCommentID INT = 0
						SELECT @EHealthInsuranceCommentID = EHealthInsuranceCommentID 
						FROM EmploymentHealthInsuranceComment 
						WHERE EmploymentHealthInsuranceID = @ID								
					EXEC Usp_IU_EmploymentHealthInsuranceComment @EHealthInsuranceCommentID, @ID, @Comments, @CreatedOrModifiedBy								
					 
					DECLARE @EHealthInsuranceMembershipID INT = 0
						SELECT @EHealthInsuranceMembershipID = EHealthInsuranceMembershipID 
						FROM EmploymentHealthInsuranceMembership 
						WHERE EmploymentHealthInsuranceID = @ID
					EXEC Usp_IU_EmploymentHealthInsuranceMembership @EHealthInsuranceMembershipID, @ID, @MembershipID, @CreatedOrModifiedBy	

					DECLARE @EHealthInsuranceCostID INT = 0
						SELECT @EHealthInsuranceCostID = EHealthInsuranceCostID
						FROM EmploymentHealthInsuranceCost
						WHERE EmploymentHealthInsuranceID = @ID
					EXEC Usp_IU_EmploymentHealthInsuranceCost @EHealthInsuranceCostID, @ID, @CostToCompany, @OutOfPocket, @CostToCompanyRateTypeID, @OutOfPocketRateTypeID, @CreatedOrModifiedBy 
				END

				EXEC Usp_GetAll_EmploymentHealthInsuranceByOATXN @EmploymentOATXNID
SET NOCOUNT OFF
	END TRY
	BEGIN CATCH
		EXEC uspErrorHandling
		--SELECT 0;
	END CATCH;
END

GO

