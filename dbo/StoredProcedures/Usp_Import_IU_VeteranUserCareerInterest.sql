

CREATE PROCEDURE [Usp_Import_IU_VeteranUserCareerInterest] 
	-- =============================================
	-- Author		: Sandip Patel
	-- Create date	: 17-02-2017
	-- Description	: Insert or update VeteranUserCareerInterest for individual
	-- Parameters	: Exec [Usp_IU_VeteranUserCareerInterest]
	-- =============================================
	@VeteranUserCareerInterestID INT = 0
	,@UserID INT = 0
	,@MinCompensation MONEY = NULL
	,@IsFindEmployment BIT = NULL
	,@IsNotWillingToMove BIT = NULL
	,@DistanceWillingToCommute NUMERIC(5,2) = NULL
	,@TimeWillingToCommute VARCHAR(50) = NULL
	,@IsPriorProfileCreated BIT = NULL
	,@MethodToBegunSearch VARCHAR(500) = NULL
	,@IsAnyOfferYouHad BIT = NULL
	,@IsAnyOfTheseOfferAccepted BIT = NULL
	,@ReasonForNotAcceptedOffer VARCHAR(500) = NULL
	,@GreatestStrengths VARCHAR(500) = NULL
	,@GreatestWeaknesses VARCHAR(500) = NULL	
	,@ExampleOfStrengthsDemonstrated VARCHAR(4000) = NULL
	,@ProfessionalAchievements VARCHAR(500) = NULL
	,@QualitiesAndCharacteristicOfEmployer VARCHAR(1500) = NULL
	,@TranslateToCivilianEmployment VARCHAR(1500) = NULL
	,@LongTermCareerGoals VARCHAR(500) = NULL

	,@IsJobOutsideOfTargetAreaPreferrable BIT = NULL
	,@ReasonToRemainInPresentArea VARCHAR(1500) = NULL
	,@IsWillingToWorkOnNonSchedule BIT = NULL
	,@TypeOfWorkSchedule VARCHAR(500) = NULL
	,@IsWillingToTravel BIT = NULL
	,@FrequencyForTravel VARCHAR(500) = NULL
	,@ReasonForOpposedToTravel VARCHAR(500) = NULL
	,@WhenAvailableToBeginWork VARCHAR(500) = NULL
	,@TypeOfEmploymentWillingToFind VARCHAR(4000) = NULL
	,@OrderToAttainThisEmployment VARCHAR(4000) = NULL

	,@VeteranUserCareerInterestJobRequireTvp VeteranUserCareerInterestJobRequireType READONLY
	,@VeteranUserCareerInterestFormOfEmploymentTvp VeteranUserCareerInterestFormOfEmploymentType READONLY
	,@VeteranUserCareerInterestFindEmploymentTvp VeteranUserCareerInterestJobRequireLocationType READONLY
	,@VeteranUserCareerInterestNotWillingToMoveTvp VeteranUserCareerInterestJobRequireLocationType READONLY
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT = 0

		IF @UserID IS NOT NULL
			OR @UserID > 0
		BEGIN
			IF (NOT EXISTS (
						SELECT 1
						FROM VeteranUserCareerInterest WITH (NOLOCK)
						WHERE UserID = @UserID
						)
					)
				BEGIN
					INSERT INTO [dbo].[VeteranUserCareerInterest] (
						UserID
						,MinCompensation
						,IsFindEmployment
						,IsNotWillingToMove
						,DistanceWillingToCommute
						,TimeWillingToCommute
						,IsPriorProfileCreated
						,MethodToBegunSearch
						,IsAnyOfferYouHad
						,IsAnyOfTheseOfferAccepted
						,ReasonForNotAcceptedOffer
						,GreatestStrengths
						,GreatestWeaknesses
						,ExampleOfStrengthsDemonstrated
						,ProfessionalAchievements
						,QualitiesAndCharacteristicOfEmployer
						,TranslateToCivilianEmployment
						,LongTermCareerGoals
						,CreatedDate
						)
					VALUES (
						@UserID
						,@MinCompensation
						,@IsFindEmployment
						,@IsNotWillingToMove
						,@DistanceWillingToCommute
						,@TimeWillingToCommute
						,@IsPriorProfileCreated
						,@MethodToBegunSearch
						,@IsAnyOfferYouHad
						,@IsAnyOfTheseOfferAccepted
						,@ReasonForNotAcceptedOffer
						,@GreatestStrengths
						,@GreatestWeaknesses
						,@ExampleOfStrengthsDemonstrated
						,@ProfessionalAchievements
						,@QualitiesAndCharacteristicOfEmployer
						,@TranslateToCivilianEmployment
						,@LongTermCareerGoals
						,GETDATE()
						)

					SET @ID = IDENT_CURRENT('VeteranUserCareerInterest')
				END
			ELSE
				BEGIN
					UPDATE [dbo].[VeteranUserCareerInterest]
					SET [MinCompensation] = @MinCompensation
						,[IsFindEmployment] = @IsFindEmployment
						,[IsNotWillingToMove] = @IsNotWillingToMove
						,[DistanceWillingToCommute] = @DistanceWillingToCommute
						,[TimeWillingToCommute] = @TimeWillingToCommute
						,[IsPriorProfileCreated] = @IsPriorProfileCreated
						,[MethodToBegunSearch] = @MethodToBegunSearch
						,[IsAnyOfferYouHad] = @IsAnyOfferYouHad
						,[IsAnyOfTheseOfferAccepted] = @IsAnyOfTheseOfferAccepted
						,[ReasonForNotAcceptedOffer] = @ReasonForNotAcceptedOffer
						,[GreatestStrengths] = @GreatestStrengths
						,GreatestWeaknesses=@GreatestWeaknesses
						,[ExampleOfStrengthsDemonstrated] = @ExampleOfStrengthsDemonstrated
						,[ProfessionalAchievements] = @ProfessionalAchievements
						,[QualitiesAndCharacteristicOfEmployer] = @QualitiesAndCharacteristicOfEmployer
						,[TranslateToCivilianEmployment] = @TranslateToCivilianEmployment
						,[LongTermCareerGoals] = @LongTermCareerGoals
						,[CreatedDate] = Getdate()
					WHERE UserID = @UserID

					--SELECT @ID = @VeteranUserCareerInterestID
					SELECT @VeteranUserCareerInterestID = VeteranUserCareerInterestID , @ID = VeteranUserCareerInterestID
								FROM [VeteranUserCareerInterest] WITH (NOLOCK)
								WHERE   UserID =@UserID
			END

			IF (@ID <> 0)
			BEGIN 
			
				-- table VeteranUserCareerInterestJobRequire
					SET IDENTITY_INSERT VeteranUserCareerInterestJobRequire ON

					DELETE VeteranUserCareerInterestJobRequire WHERE 
								VeteranUserCareerInterestJobRequireID NOT IN (SELECT VeteranUserCareerInterestJobRequireID
									FROM @VeteranUserCareerInterestJobRequireTvp)


					UPDATE [dbo].[VeteranUserCareerInterestJobRequire]
					SET TypeOfPosition = a.YouFeelPosition
						,TypeOfIndustry = a.YouFeelPositionInIndustry
					FROM @VeteranUserCareerInterestJobRequireTvp a
					WHERE a.VeteranUserCareerInterestJobRequireID = [VeteranUserCareerInterestJobRequire].VeteranUserCareerInterestJobRequireID
				

					INSERT INTO VeteranUserCareerInterestJobRequire (
						VeteranUserCareerInterestJobRequireID
						,VeteranUserCareerInterestID
						,TypeOfPosition
						,TypeOfIndustry
						)
					SELECT VeteranUserCareerInterestJobRequireID
						,@ID
						,a.YouFeelPosition
						,a.YouFeelPositionInIndustry
					FROM @VeteranUserCareerInterestJobRequireTvp a
					WHERE VeteranUserCareerInterestJobRequireID NOT IN 
						(SELECT VeteranUserCareerInterestJobRequireID
								 FROM VeteranUserCareerInterestJobRequire WITH(NOLOCK)
								 WHERE VeteranUserCareerInterestID=@ID)

					


					
				SET IDENTITY_INSERT VeteranUserCareerInterestJobRequire OFF

				--Table VeteranUserCareerInterestFormOfEmployment

 
				IF Exists (SELECT 1 FROM @VeteranUserCareerInterestFormOfEmploymentTvp a)
					BEGIN
						DELETE VeteranUserCareerInterestFormOfEmployment WHERE 
								VeteranUserCareerInterestFormOfEmploymentID NOT IN (SELECT VeteranUserCareerInterestFormOfEmploymentID
									FROM @VeteranUserCareerInterestFormOfEmploymentTvp)


						SET IDENTITY_INSERT VeteranUserCareerInterestFormOfEmployment ON;

						INSERT INTO VeteranUserCareerInterestFormOfEmployment (
							VeteranUserCareerInterestFormOfEmploymentID
							,VeteranUserCareerInterestID
							,JobTypeID
							)
						SELECT A.VeteranUserCareerInterestFormOfEmploymentID
							,@ID
							,A.JobTypeID
						FROM @VeteranUserCareerInterestFormOfEmploymentTvp A 
						WHERE VeteranUserCareerInterestFormOfEmploymentID NOT IN 
							(SELECT VeteranUserCareerInterestFormOfEmploymentID
								 FROM VeteranUserCareerInterestFormOfEmployment WITH(NOLOCK)
								 WHERE VeteranUserCareerInterestID=@ID)
						
						SET IDENTITY_INSERT VeteranUserCareerInterestFormOfEmployment OFF;

						
						UPDATE  VeteranUserCareerInterestFormOfEmployment SET 
							VeteranUserCareerInterestID = @ID
							,JobTypeID = A.JobTypeID
						FROM @VeteranUserCareerInterestFormOfEmploymentTvp A 
											WHERE VeteranUserCareerInterestFormOfEmployment.VeteranUserCareerInterestFormOfEmploymentID 
											= A.VeteranUserCareerInterestFormOfEmploymentID
					END
				ELSE
					BEGIN
						DELETE VeteranUserCareerInterestFormOfEmployment 
							WHERE VeteranUserCareerInterestID=@ID
					END
				-- Table VeteranUserCareerInterestFindEmployment
				IF @IsFindEmployment = 1
					BEGIN
						DELETE VeteranUserCareerInterestFindEmployment WHERE 
								VeteranUserCareerInterestFindEmploymentID NOT IN (SELECT VeteranUserCareerInterestJobRequireLocationID
									FROM @VeteranUserCareerInterestFindEmploymentTvp)

						SET IDENTITY_INSERT VeteranUserCareerInterestFindEmployment ON;

						INSERT INTO VeteranUserCareerInterestFindEmployment (
							VeteranUserCareerInterestFindEmploymentID
							,VeteranUserCareerInterestID
							,CityID
							,StateID
							)
						SELECT A.VeteranUserCareerInterestJobRequireLocationID
							, @ID
							,a.CityID
							,A.StateID							
						FROM @VeteranUserCareerInterestFindEmploymentTvp a
							WHERE VeteranUserCareerInterestJobRequireLocationID NOT IN
								 (SELECT VeteranUserCareerInterestFindEmploymentID
									 FROM VeteranUserCareerInterestFindEmployment WITH(NOLOCK)
									WHERE VeteranUserCareerInterestID=@ID)
							
						SET IDENTITY_INSERT VeteranUserCareerInterestFindEmployment OFF;
						
						UPDATE [dbo].VeteranUserCareerInterestFindEmployment
						SET VeteranUserCareerInterestID = @ID
							,CityID = a.CityID
							,StateID = a.StateID
						FROM @VeteranUserCareerInterestFindEmploymentTvp a
						WHERE  a.VeteranUserCareerInterestJobRequireLocationID = VeteranUserCareerInterestFindEmployment.[VeteranUserCareerInterestFindEmploymentID]
			 
					END
				ELSE
					BEGIN
						DELETE VeteranUserCareerInterestFindEmployment 
							WHERE VeteranUserCareerInterestID=@ID
					END
				--- Table VeteranUserCareerInterestIsNotWillingToMove
				IF @IsNotWillingToMove = 1
					BEGIN
						DELETE VeteranUserCareerInterestNotWillingToMove WHERE 
								VeteranUserCareerInterestNotWillingToMoveID NOT IN (SELECT VeteranUserCareerInterestJobRequireLocationID
									FROM @VeteranUserCareerInterestNotWillingToMoveTvp)



						SET IDENTITY_INSERT VeteranUserCareerInterestNotWillingToMove ON;

						INSERT INTO VeteranUserCareerInterestNotWillingToMove (
							VeteranUserCareerInterestNotWillingToMoveID
							,VeteranUserCareerInterestID
							,CityID
							,StateID
							)
						SELECT A.VeteranUserCareerInterestJobRequireLocationID
							, @ID
							,a.CityID
							,A.StateID							
						FROM @VeteranUserCareerInterestNotWillingToMoveTvp a
							WHERE VeteranUserCareerInterestJobRequireLocationID 
							NOT IN (SELECT VeteranUserCareerInterestNotWillingToMoveID 
								FROM VeteranUserCareerInterestNotWillingToMove
								WHERE VeteranUserCareerInterestID=@ID)
								
	
						SET IDENTITY_INSERT VeteranUserCareerInterestNotWillingToMove OFF;


						UPDATE [dbo].VeteranUserCareerInterestNotWillingToMove
						SET VeteranUserCareerInterestID = @ID
							,CityID = a.CityID
							,StateID = a.StateID
						FROM @VeteranUserCareerInterestNotWillingToMoveTvp a
						WHERE  a.VeteranUserCareerInterestJobRequireLocationID = VeteranUserCareerInterestNotWillingToMove.VeteranUserCareerInterestNotWillingToMoveID

					 
					END
				ELSE
					BEGIN
						DELETE VeteranUserCareerInterestNotWillingToMove 
							WHERE VeteranUserCareerInterestID=@ID
					END

				IF NOT EXISTS (
						SELECT 1
						FROM VeteranUserCareerInterestRightPosition WITH (NOLOCK)
						WHERE VeteranUserCareerInterestID = @ID
						)
					BEGIN
						
						INSERT INTO VeteranUserCareerInterestRightPosition (
							VeteranUserCareerInterestID
							,IsJobOutsideOfTargetAreaPreferrable
							,ReasonToRemainInPresentArea
							,IsWillingToWorkOnNonSchedule
							,TypeOfWorkSchedule
							,IsWillingToTravel
							,FrequencyForTravel
							,ReasonForOpposedToTravel
							,WhenAvailableToBeginWork
							,TypeOfEmploymentWillingToFind
							,OrderToAttainThisEmployment
							)
						VALUES (
							@ID
							,@IsJobOutsideOfTargetAreaPreferrable
							,@ReasonToRemainInPresentArea
							,@IsWillingToWorkOnNonSchedule
							,@TypeOfWorkSchedule
							,@IsWillingToTravel
							,@FrequencyForTravel
							,@ReasonForOpposedToTravel
							,@WhenAvailableToBeginWork
							,@TypeOfEmploymentWillingToFind
							,@OrderToAttainThisEmployment
							)
						
					END
				ELSE
					BEGIN
						UPDATE [dbo].[VeteranUserCareerInterestRightPosition]
						SET [IsJobOutsideOfTargetAreaPreferrable] = @IsJobOutsideOfTargetAreaPreferrable
							,[ReasonToRemainInPresentArea] = @ReasonToRemainInPresentArea
							,IsWillingToWorkOnNonSchedule = @IsWillingToWorkOnNonSchedule
							,[TypeOfWorkSchedule] = @TypeOfWorkSchedule
							,[IsWillingToTravel] = @IsWillingToTravel
							,[FrequencyForTravel] = @FrequencyForTravel
							,[ReasonForOpposedToTravel] = @ReasonForOpposedToTravel
							,[WhenAvailableToBeginWork] = @WhenAvailableToBeginWork
							,[TypeOfEmploymentWillingToFind] = @TypeOfEmploymentWillingToFind
							,[OrderToAttainThisEmployment] = @OrderToAttainThisEmployment
						WHERE [VeteranUserCareerInterestID] = @ID
				END
			END
			
		END
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

