


CREATE PROCEDURE [Usp_IU_EmploymentHealthInsuranceComment]
--================================================
--	Author		: SANDIP PATEL	 
--	Created On	: 28/3/2017
--	Description	: [Usp_IU_EmploymentHealthInsuranceComment]
--	Parameters	: EXEC Usp_IU_EmploymentHealthInsuranceComment 0, AETNA, 1078			
--================================================
	@EHealthInsuranceCommentID int = 0
	,@EmploymentHealthInsuranceID int = 0
	,@Comments varchar(max) = NULL   
	,@CreatedOrModifiedBy INT = 0
AS
BEGIN
	BEGIN TRY
		---SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
		SET NOCOUNT ON
		DECLARE @ID INT
		
		IF (@Comments  IS NOT NULL and @Comments <> '')
			BEGIN
				IF (@EHealthInsuranceCommentID = 0 or NOT EXISTS (SELECT 1 
																			FROM EmploymentHealthInsuranceComment 
																			WHERE EHealthInsuranceCommentID = @EHealthInsuranceCommentID))
						BEGIN
							INSERT INTO [dbo].[EmploymentHealthInsuranceComment]
									  (EmploymentHealthInsuranceID
									  ,Comments
									  ,[CreatedBy]
									  ,[CreatedDate])
								 VALUES
									  (@EmploymentHealthInsuranceID
									  ,@Comments
									  ,@CreatedOrModifiedBy
									  ,GETDATE())

							SET @ID = IDENT_CURRENT('EmploymentHealthInsuranceComment')	
						END	
					ELSE
						BEGIN				
							UPDATE [dbo].EmploymentHealthInsuranceComment SET	
								 EmploymentHealthInsuranceID  =   @EmploymentHealthInsuranceID
								 ,Comments		    =   @Comments
								 ,[ModifiedBy]		    =   @CreatedOrModifiedBy
								 ,[ModifiedDate]	    =   GETDATE()
								WHERE EHealthInsuranceCommentID = @EHealthInsuranceCommentID

							SET @ID = @EHealthInsuranceCommentID
						END
					
			END
		ELSE
			BEGIN
				DELETE FROM [dbo].EmploymentHealthInsuranceComment WHERE EHealthInsuranceCommentID = @EHealthInsuranceCommentID	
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

