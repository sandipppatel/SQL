


CREATE PROCEDURE [Beta_usp_IU_HealthInsuranceMaster]
--================================================
-- Author :HARESH KYADA 
-- Create date	: 09/13/2017
--	Description	: [Usp_IU_HealthInsuranceMaster]
--	Parameters	: EXEC Usp_IU_HealthInsuranceMaster 0, AETNA, 1078			
--================================================
	@HealthInsuranceID int = 0
	,@HealthInsuranceName varchar(1000) = ''   
	,@CreatedOrModifiedBy INT = 0
	,@CompanyID TINYINT=NULL
	,@InsuranceTypeID INT=NULL
AS
BEGIN
	BEGIN TRY
		---SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
		SET NOCOUNT ON
		DECLARE @ID INT
		
		IF (@HealthInsuranceName  IS NOT NULL and @HealthInsuranceName <> '')
				BEGIN
				IF (@HealthInsuranceID = 0 or NOT EXISTS (SELECT 1 
															FROM HealthInsuranceMaster 
														WHERE HealthInsuranceID = @HealthInsuranceID))
						BEGIN
							INSERT INTO [dbo].[HealthInsuranceMaster]
									  (
									  [HealthInsuranceName]
									  ,[CreatedBy]
									  ,[CreatedDate]
									  ,[ModifiedBy]
									  ,[ModifiedDate]
									  ,CompanyID 
									  ,InsuranceTypeID
									  )
								 VALUES
									  (
										@HealthInsuranceName
										,@CreatedOrModifiedBy
										,GETDATE()
										,NULL
										,GETDATE()
										,@CompanyID
										,@InsuranceTypeID )

							SET @ID = IDENT_CURRENT('HealthInsuranceMaster')	
						END	
					ELSE
						BEGIN				
							UPDATE [dbo].HealthInsuranceMaster 
								SET	
									[HealthInsuranceName]  =   @HealthInsuranceName
									,[ModifiedBy]		    =   @CreatedOrModifiedBy
									,[ModifiedDate]	    =   GETDATE()
									,CompanyID=@CompanyID
									,InsuranceTypeID=@InsuranceTypeID
								WHERE [HealthInsuranceID] = @HealthInsuranceID

							SET @ID = @HealthInsuranceID
						END					
				END
	SELECT @ID;							
SET NOCOUNT OFF
	END TRY
	BEGIN CATCH
		EXEC uspErrorHandling
		SELECT 0;
	END CATCH;
END

GO

