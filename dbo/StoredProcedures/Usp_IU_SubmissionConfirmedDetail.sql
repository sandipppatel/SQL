CREATE PROCEDURE [Usp_IU_SubmissionConfirmedDetail]
--==============================================================
--	Author		: Nehal
--	Created On	: 01/06/2015
--	Description	: [Usp_IU_SubmissionConfirmedDetail]
/*
	Parameters	:
			EXEC  [dbo].[Usp_IU_SubmissionConfirmedDetail]
				//Will provide you param soon		
*/
--==============================================================
		@SubmissionConfirmedDetailID int = 0
		,@SelectionID int = 0
		,@JoiningTimeText varchar(500) = NULL
		,@IsConfirmationReceived bit = 0
		,@ConfRcvDetail varchar(500) = NULL
		,@IsReferenceReceived bit = 0
		,@RefRcvDetail varchar(500) = NULL
		,@Nationality varchar(100) = NULL
		,@IsCrimeAdmitted bit = 0
		,@CrimeDetail varchar(500) = NULL
		,@ReasonForChange varchar(1000) = NULL
		,@IsSubmittedIn3MonthsForClient bit = 0
		,@SubmissionDetail varchar(1000) = NULL
		,@IsGraduate bit = 0
		,@EducationDetail varchar(500) = NULL
		,@CanProvideEducationProof bit = 0
		,@AnyOtherInterviewOrJobOffer varchar(1000) = NULL
		,@Transportation varchar(500) = NULL
		,@DeviceConfirmation varchar(500) = NULL
		,@DressCode varchar(500) = NULL
		,@ManufacturingEnvironment varchar(500) = NULL
		,@Attendance varchar(500) = NULL
		,@Keypoints varchar(500) = NULL	
AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON
		DECLARE @ID INT

		IF NOT EXISTS(SELECT 1 
						FROM dbo.[SubmissionConfirmedDetail]  WITH(NOLOCK) 
						WHERE SelectionID = @SelectionID)
			BEGIN
				IF(NOT EXISTS (
								SELECT 1 
								FROM dbo.[SubmissionConfirmedDetail] WITH(NOLOCK) 
								WHERE SubmissionConfirmedDetailID = @SubmissionConfirmedDetailID
							)
					) 
					BEGIN
						INSERT INTO [dbo].[SubmissionConfirmedDetail]
						(
							SelectionID,
							JoiningTimeText,
							IsConfirmationReceived,
							ConfRcvDetail,
							IsReferenceReceived,
							RefRcvDetail,						
							Nationality,
							IsCrimeAdmitted,
							CrimeDetail,
							ReasonForChange,
							IsSubmittedIn3MonthsForClient,
							SubmissionDetail,
							IsGraduate,
							EducationDetail,
							CanProvideEducationProof,
							AnyOtherInterviewOrJobOffer,
							Transportation,
							DeviceConfirmation,
							DressCode,
							ManufacturingEnvironment,
							Attendance,
							Keypoints
						)
						VALUES
						(
							@SelectionID
							,@JoiningTimeText
							,@IsConfirmationReceived
							,@ConfRcvDetail
							,@IsReferenceReceived
							,@RefRcvDetail
							,@Nationality
							,@IsCrimeAdmitted
							,@CrimeDetail
							,@ReasonForChange
							,@IsSubmittedIn3MonthsForClient
							,@SubmissionDetail
							,@IsGraduate
							,@EducationDetail
							,@CanProvideEducationProof
							,@AnyOtherInterviewOrJobOffer
							,@Transportation
							,@DeviceConfirmation
							,@DressCode
							,@ManufacturingEnvironment
							,@Attendance
							,@Keypoints
						)
						SET @ID = IDENT_CURRENT('SubmissionConfirmedDetail')
					END
			END
		ELSE
			BEGIN
				--Update code goes here
				SELECT @SubmissionConfirmedDetailID = SubmissionConfirmedDetailID
				FROM SubmissionConfirmedDetail WITH(NOLOCK) 
				WHERE SelectionID=@SelectionID

					UPDATE SubmissionConfirmedDetail
						SET 
							--SelectionID = @SelectionID,
							JoiningTimeText = @JoiningTimeText,
							IsConfirmationReceived = @IsConfirmationReceived,
							ConfRcvDetail = @ConfRcvDetail,
							IsReferenceReceived = @IsReferenceReceived,
							RefRcvDetail = @RefRcvDetail,
							Nationality = @Nationality,
							IsCrimeAdmitted = @IsCrimeAdmitted,
							CrimeDetail = @CrimeDetail,
							ReasonForChange = @ReasonForChange,
							IsSubmittedIn3MonthsForClient = @IsSubmittedIn3MonthsForClient,
							SubmissionDetail = @SubmissionDetail,
							IsGraduate = @IsGraduate,
							EducationDetail = @EducationDetail,
							CanProvideEducationProof = @CanProvideEducationProof,
							AnyOtherInterviewOrJobOffer = @AnyOtherInterviewOrJobOffer,
							Transportation = @Transportation,
							DeviceConfirmation = @DeviceConfirmation,
							DressCode = @DressCode,
							ManufacturingEnvironment = @ManufacturingEnvironment,
							Attendance = @Attendance,
							Keypoints = @Keypoints
						WHERE SelectionID = @SelectionID
						
					SET @ID = @SubmissionConfirmedDetailID
				END

			SELECT @ID
	SET NOCOUNT OFF
	END TRY
	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO

