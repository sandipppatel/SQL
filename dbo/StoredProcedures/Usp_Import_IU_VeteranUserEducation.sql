

CREATE PROCEDURE [Usp_Import_IU_VeteranUserEducation]
	-- =============================================
	-- Author		: Sandip Patel
	-- Create date	: 16-02-2017
	-- Description	: Insert or update VeteranUserEducation for individual 
	-- Parameters	: Exec [Usp_IU_VeteranUserEducation]
	-- =============================================
	@VeteranUserEducationID	int	 = 0
	,@UserID	int	= 0
	,@CivilianEducationID	int	= 0
	,@SchoolName	Varchar(150) = NULL
	,@SchoolCompletionDate	Varchar(20) = NULL
	,@HaveAnySpecialtyID int =0
	,@PresentlyEnrolledAnyClassID int =0
	,@ApplyFutureStudyID int=0
	,@DegreeCertificate	Varchar(150) = NULL
	,@AreaOfInterested	Varchar(1000) = NULL
	----PresentStudy
    ,@VeteranUserEducationPresentStudyingID INT	= 0
    ,@PresentSchoolName Varchar(150) = NULL
    ,@PresentCourseWork Varchar(250) = NULL
    ,@DoPlanforGraduateID INT = 0
    ,@WhenPlanforGraduate Varchar(20) = NULL
	----FutureStudy
    ,@VeteranUserEducationFutureStudyID INT	= 0
    ,@FutureSchoolName Varchar(150) = NULL
    ,@FutureCourseWork Varchar(250) = NULL
    ,@ReasonForNeedStudy Varchar(500) = NULL
    ,@HavebeenAcceptedIntoSchoolID INT = 0
	,@SpecialtyTvp  VeteranUserEducationSpecialtyType READONLY
	
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT = 0 
		IF @CivilianEducationID=0
			SET  @CivilianEducationID=null
		IF @HavebeenAcceptedIntoSchoolID=0
			SET @HavebeenAcceptedIntoSchoolID=null
		IF @DoPlanforGraduateID=0
			SET @DoPlanforGraduateID=null




		 IF  @UserID IS NOT NULL OR @UserID > 0 
			BEGIN
 
			IF ( NOT EXISTS ( SELECT 1 FROM VeteranUserEducation WITH (NOLOCK)
						WHERE    UserID =@UserID
						))
			BEGIN

				INSERT INTO [dbo].[VeteranUserEducation]
						   ([UserID]
						   ,[CivilianEducationID]
						   ,[SchoolName]
						   ,[SchoolCompletionDate]
						   ,[DegreeCertificate]
						   ,[HaveAnySpecialtyID]
						   ,[PresentlyEnrolledAnyClassID]
						   ,[ApplyFutureStudyID]
						   ,[AreaOfInterested]
						   ,[CreatedDate])
					 VALUES
						   (@UserID
						   ,@CivilianEducationID
						   ,@SchoolName
						   ,@SchoolCompletionDate
						   ,@DegreeCertificate
						   ,@HaveAnySpecialtyID
						   ,@PresentlyEnrolledAnyClassID
						   ,@ApplyFutureStudyID
						   ,@AreaOfInterested
						   ,GETDATE())
 


				SET @ID = IDENT_CURRENT('VeteranUserEducation')

			END
			ELSE
			BEGIN
				
					UPDATE [dbo].[VeteranUserEducation]
					   SET [CivilianEducationID] = @CivilianEducationID
						  ,[SchoolName] = @SchoolName
						  ,[SchoolCompletionDate] = @SchoolCompletionDate
						  ,[DegreeCertificate] = @DegreeCertificate
						  ,[HaveAnySpecialtyID] = @HaveAnySpecialtyID
						  ,[PresentlyEnrolledAnyClassID] = @PresentlyEnrolledAnyClassID
						  ,[ApplyFutureStudyID] = @ApplyFutureStudyID
						  ,[AreaOfInterested] = @AreaOfInterested
						  
				WHERE   UserID =@UserID

				SELECT @VeteranUserEducationID = VeteranUserEducationID , @ID = VeteranUserEducationID  
							FROM VeteranUserEducation WITH (NOLOCK)
							WHERE   UserID =@UserID

			END
 
			IF(@ID <> 0)
				BEGIN

					-- table VeteranUserEducationPresentStudying
					IF @PresentlyEnrolledAnyClassID = 1
						BEGIN
							
							
							IF NOT EXISTS(SELECT * FROM  VeteranUserEducationPresentStudying WITH(NOLOCK)
								WHERE VeteranUserEducationPresentStudyingID =@VeteranUserEducationPresentStudyingID)
									BEGIN
										SET IDENTITY_INSERT VeteranUserEducationPresentStudying ON

										INSERT INTO VeteranUserEducationPresentStudying
											(VeteranUserEducationPresentStudyingID
											,VeteranUserEducationID
											,PresentSchoolName
											,PresentCourseWork
											,DoPlanforGraduateID
											,WhenPlanforGraduate)
										VALUES(@VeteranUserEducationPresentStudyingID
											,@ID
											,@PresentSchoolName
											,@PresentCourseWork
											,@DoPlanforGraduateID
											,@WhenPlanforGraduate)
										
										SET IDENTITY_INSERT VeteranUserEducationPresentStudying OFF
									END
								ELSE
									BEGIN
										UPDATE VeteranUserEducationPresentStudying
											SET PresentSchoolName=@PresentSchoolName
											,PresentCourseWork=@PresentCourseWork
											,DoPlanforGraduateID=@DoPlanforGraduateID
											,WhenPlanforGraduate=@WhenPlanforGraduate
										WHERE VeteranUserEducationPresentStudyingID =@VeteranUserEducationPresentStudyingID
									END

						END
					ELSE
						BEGIN
							DELETE FROM VeteranUserEducationPresentStudying WHERE VeteranUserEducationID=@ID
						END
					
					----VeteranUserEducationFutureStudy
					IF @ApplyFutureStudyID = 1
						BEGIN
							IF NOT EXISTS(SELECT * FROM  VeteranUserEducationFutureStudy WITH(NOLOCK)
								WHERE VeteranUserEducationFutureStudyID =@VeteranUserEducationFutureStudyID)
									BEGIN
										SET IDENTITY_INSERT VeteranUserEducationFutureStudy ON

										INSERT INTO VeteranUserEducationFutureStudy
											(VeteranUserEducationFutureStudyID
											,VeteranUserEducationID
											,FutureSchoolName
											,FutureCourseWork
											,ReasonForNeedStudy
											,HavebeenAcceptedIntoSchoolID)
										VALUES(@VeteranUserEducationFutureStudyID
											,@ID
											,@FutureSchoolName
											,@FutureCourseWork
											,@ReasonForNeedStudy
											,@HavebeenAcceptedIntoSchoolID)
									END
								ELSE
									BEGIN
										UPDATE VeteranUserEducationFutureStudy
											SET FutureSchoolName=@FutureSchoolName
											,FutureCourseWork=@FutureCourseWork
											,ReasonForNeedStudy=@ReasonForNeedStudy
											,HavebeenAcceptedIntoSchoolID=@HavebeenAcceptedIntoSchoolID
										WHERE VeteranUserEducationFutureStudyID =@VeteranUserEducationFutureStudyID
									END
						END
					ELSE
						BEGIN
							DELETE FROM VeteranUserEducationFutureStudy WHERE VeteranUserEducationID=@ID
						END
					
					----VeteranUserEducationSpecialty
					IF @HaveAnySpecialtyID = 1
						BEGIN
							DELETE FROM VeteranUserEducationSpecialty WHERE VeteranUserEducationSpecialtyID 
										NOT IN (SELECT VeteranUserEducationSpecialtyID FROM @SpecialtyTvp )



							UPDATE VeteranUserEducationSpecialty  
								SET VeteranUserEducationSpecialty.SpecialtyName = a.SpecialtyName
									,VeteranUserEducationSpecialty.HonorReceivedDetail=a.HonorReceivedDetail
									,VeteranUserEducationSpecialty.ExtracurricularActivities=a.ExtracurricularActivities														
							FROM @SpecialtyTvp a where a.VeteranUserEducationSpecialtyID
							=VeteranUserEducationSpecialty.VeteranUserEducationSpecialtyID;

							SET IDENTITY_INSERT VeteranUserEducationSpecialty ON;

							INSERT INTO VeteranUserEducationSpecialty
								(VeteranUserEducationSpecialtyID,
									VeteranUserEducationID,
									SpecialtyName,
									HonorReceivedDetail,
									ExtracurricularActivities)
							SELECT VeteranUserEducationSpecialtyID,
									@ID,
									SpecialtyName,
									HonorReceivedDetail,
									ExtracurricularActivities
								FROM @SpecialtyTvp where VeteranUserEducationSpecialtyID NOT IN (SELECT VeteranUserEducationSpecialtyID FROM VeteranUserEducationSpecialty )

							SET IDENTITY_INSERT VeteranUserEducationSpecialty OFF;							

						END
					ELSE
						BEGIN
							DELETE FROM VeteranUserEducationSpecialty WHERE VeteranUserEducationID=@ID
						END  
				END
			END	
		
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

