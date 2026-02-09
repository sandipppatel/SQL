


CREATE PROCEDURE [Usp_IU_EmploymentHealthInsuranceMembership]
--================================================
--	Author		: SANDIP PATEL	 
--	Created On	: 28/3/2017
--	Description	: [Usp_IU_EmploymentHealthInsuranceMembership]
--	Parameters	: EXEC Usp_IU_EmploymentHealthInsuranceMembership 0, AETNA, 1078			
--================================================
	@EHealthInsuranceMembershipID int = 0
	,@EmploymentHealthInsuranceID int = 0
	,@MembershipID varchar(50) = NULL   
	,@CreatedOrModifiedBy INT = 0
AS
BEGIN
	BEGIN TRY
		---SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
		SET NOCOUNT ON
		DECLARE @ID INT
		
		IF (@MembershipID  IS NOT NULL and @MembershipID <> '')
			BEGIN
				IF (@EHealthInsuranceMembershipID = 0 or NOT EXISTS (SELECT 1 
																			FROM EmploymentHealthInsuranceMembership 
																			WHERE EHealthInsuranceMembershipID = @EHealthInsuranceMembershipID))
						BEGIN
							INSERT INTO [dbo].[EmploymentHealthInsuranceMembership]
									  (EmploymentHealthInsuranceID
									  ,MembershipID
									  ,[CreatedBy]
									  ,[CreatedDate])
								 VALUES
									  (@EmploymentHealthInsuranceID
									  ,@MembershipID
									  ,@CreatedOrModifiedBy
									  ,GETDATE())

							SET @ID = IDENT_CURRENT('EmploymentHealthInsuranceMembership')	
						END	
					ELSE
						BEGIN				
							UPDATE [dbo].EmploymentHealthInsuranceMembership 
								SET	EmploymentHealthInsuranceID  =   @EmploymentHealthInsuranceID
									,MembershipID		    =   @MembershipID
									,[ModifiedBy]		    =   @CreatedOrModifiedBy
									,[ModifiedDate]	    =   GETDATE()
								WHERE EHealthInsuranceMembershipID = @EHealthInsuranceMembershipID

							SET @ID = @EHealthInsuranceMembershipID
						END					
			END
		ELSE
			BEGIN
				DELETE FROM [dbo].EmploymentHealthInsuranceMembership WHERE EHealthInsuranceMembershipID = @EHealthInsuranceMembershipID
			END
SET NOCOUNT OFF
	END TRY
	BEGIN CATCH
		EXEC uspErrorHandling
		--SELECT 0;
	END CATCH;
END

GO

