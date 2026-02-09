



CREATE PROCEDURE [Usp_Import_IU_VeteranUserPastCivilianEmployment]
	-- =============================================
	-- Author		: Sandip Patel
	-- Create date	: 17-02-2017
	-- Description	: Insert or update VeteranUserPastCivilianEmployment for individual 
	-- Parameters	: Exec [VeteranUserPastCivilianEmployment]
	-- =============================================
	@VeteranUserPastCivilianEmploymentID	int	 = 0
	,@UserID	int	= 0
	,@HadAnyCivilianEmploymentID INT= 0
	,@PastCivilianDetailType  VeteranUserPastCivilianEmploymentDetailType READONLY
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT = 0 
	
		 IF  @UserID IS NOT NULL OR @UserID > 0 
			BEGIN
 
			IF ( NOT EXISTS ( SELECT 1 FROM VeteranUserPastCivilianEmployment WITH (NOLOCK)
						WHERE UserID =@UserID
						))
				BEGIN
					INSERT INTO [dbo].[VeteranUserPastCivilianEmployment]
							   ([UserID]
							   ,[HadAnyCivilianEmploymentID]
							   ,[CreatedDate])
						 VALUES
							   (@UserID
							   ,@HadAnyCivilianEmploymentID
							   ,GETDATE())
 					SET @ID = IDENT_CURRENT('VeteranUserPastCivilianEmployment')
				END
			ELSE
				BEGIN
					UPDATE [dbo].[VeteranUserPastCivilianEmployment]
					   SET HadAnyCivilianEmploymentID =  @HadAnyCivilianEmploymentID
					WHERE UserID =@UserID
					
					--SELECT @ID = @VeteranUserPastCivilianEmploymentID
						SELECT @VeteranUserPastCivilianEmploymentID = VeteranUserPastCivilianEmploymentID , @ID = VeteranUserPastCivilianEmploymentID
							FROM [VeteranUserPastCivilianEmployment] WITH (NOLOCK)
							WHERE   UserID =@UserID

				END
 
			IF(@ID <> 0)
				BEGIN
					-- tbale [VeteranUserPastCivilianEmploymentdetail]
					IF @HadAnyCivilianEmploymentID  = 1
						BEGIN
							
							DELETE FROM VeteranUserPastCivilianEmploymentDetail WHERE NOT EXISTS (SELECT 1 FROM @PastCivilianDetailType a 
									WHERE a.VeteranUserPastCivilianEmploymentDetailID
									=VeteranUserPastCivilianEmploymentDetail.VeteranUserPastCivilianEmploymentDetailID )


							UPDATE VeteranUserPastCivilianEmploymentDetail  
									SET VeteranUserPastCivilianEmploymentDetail.CompanyName = a.CompanyName
										,VeteranUserPastCivilianEmploymentDetail.CompanyLocation=a.CompanyLocation
										,VeteranUserPastCivilianEmploymentDetail.PositionName=a.PositionName
										,VeteranUserPastCivilianEmploymentDetail.EmploymentStartDate=a.EmploymentStartDate
										,VeteranUserPastCivilianEmploymentDetail.EmploymentEndDate=a.EmploymentEndDate
										,VeteranUserPastCivilianEmploymentDetail.AccomplishmentPosition=a.AccomplishmentPosition
										,VeteranUserPastCivilianEmploymentDetail.MonthlyIncome=a.MonthlyIncome
								FROM @PastCivilianDetailType a 
									WHERE a.VeteranUserPastCivilianEmploymentDetailID
									=VeteranUserPastCivilianEmploymentDetail.VeteranUserPastCivilianEmploymentDetailID

							SET IDENTITY_INSERT VeteranUserPastCivilianEmploymentDetail ON;

							INSERT INTO VeteranUserPastCivilianEmploymentDetail
									(VeteranUserPastCivilianEmploymentDetailID,
										VeteranUserPastCivilianEmploymentID,
										CompanyName,
										CompanyLocation,
										PositionName,
										EmploymentStartDate,
										EmploymentEndDate,
										AccomplishmentPosition,
										MonthlyIncome)
							SELECT VeteranUserPastCivilianEmploymentDetailID, 
									@ID,
									A.CompanyName,
									A.CompanyLocation,
									A.PositionName,
									A.EmploymentStartDate,
									A.EmploymentEndDate,
									A.AccomplishmentPosition,
									A.MonthlyIncome
							FROM @PastCivilianDetailType A WHERE NOT EXISTS (SELECT 1 FROM VeteranUserPastCivilianEmploymentDetail B WHERE B.VeteranUserPastCivilianEmploymentDetailID = A.VeteranUserPastCivilianEmploymentDetailID)

							SET IDENTITY_INSERT VeteranUserPastCivilianEmploymentDetail OFF;

						END
					ELSE 
						BEGIN
							DELETE FROM VeteranUserPastCivilianEmploymentDetail 
								WHERE VeteranUserPastCivilianEmploymentID=@ID
						END


					 
				END	
			END	
		
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

