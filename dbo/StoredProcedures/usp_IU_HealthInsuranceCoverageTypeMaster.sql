


CREATE PROCEDURE [usp_IU_HealthInsuranceCoverageTypeMaster]
--================================================
--	Author		: SANDIP PATEL	 
--	Created On	: 28/3/2017
--	Description	: [Usp_IU_HealthInsuranceCoverageType]
--	Parameters	: EXEC Usp_IU_HealthInsuranceCoverageTypeMaster
--================================================
	@HealthInsuranceCoverageTypeID int = 0
	,@TypeOfCoverage varchar(30) = ''   
	,@CreatedOrModifiedBy INT = 0
AS
BEGIN
	BEGIN TRY
		---SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
		SET NOCOUNT ON
		DECLARE @ID INT
		
		IF (@TypeOfCoverage IS NOT NULL and @TypeOfCoverage <> '')
				BEGIN
					IF (@HealthInsuranceCoverageTypeID = 0 OR NOT EXISTS (SELECT 1 
																			FROM HealthInsuranceCoverageType WITH(NOLOCK) 
																			WHERE [HealthInsuranceCoverageTypeID] = @HealthInsuranceCoverageTypeID))
						BEGIN

							 INSERT INTO [dbo].[HealthInsuranceCoverageType]
									  (
									  [TypeOfCoverage]
									  ,[CreatedBy]
									  ,[CreatedDate]
									  ,[ModifiedBy]
									  ,[ModifiedDate]
									  )
								 VALUES
									  (
									  @TypeOfCoverage
									  ,@CreatedOrModifiedBy
									  ,GETDATE()
									  ,NULL
									  ,GETDATE())

							SET @ID = IDENT_CURRENT('HealthInsuranceCoverageType')	
						END	
					ELSE
						BEGIN				
							UPDATE [dbo].HealthInsuranceCoverageType 
								SET	
									[TypeOfCoverage]  =   @TypeOfCoverage
									,[ModifiedBy]		    =   @CreatedOrModifiedBy
									,[ModifiedDate]	    =   GETDATE()
								WHERE [HealthInsuranceCoverageTypeID] = @HealthInsuranceCoverageTypeID 

							SET @ID = @HealthInsuranceCoverageTypeID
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

