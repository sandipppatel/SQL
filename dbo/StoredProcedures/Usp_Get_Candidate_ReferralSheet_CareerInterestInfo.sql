CREATE PROCEDURE [Usp_Get_Candidate_ReferralSheet_CareerInterestInfo]
	-- =============================================
	-- Author		: Sandip Patel
	-- Create date	: 17-01-2017
	-- Peremeters	: GET THE CANDIDATE REFERRAL INFORMATION
	--	Exec Usp_Get_Candidate_ReferralSheet_CareerInterestInfo 952673
	-- =============================================
	@CandidateID INT = 0	
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;
		Declare @UniqueID varchar(50) =null
		Declare @UserID int=NULL
		-- --- --- --- Set Veterans import UserID from CandidateID -- --- - -- --  -
		select @UniqueID=PortalResumeID from CandidatePortal where CandidateID=@CandidateID and PortalNameID=12		
		Select @UserID=UserID from VeteranUserMaster where VeteranUniqueID=@UniqueID
		-- -- - - --- - -- End of set value - - -- - -- - - -

		
		DECLARE @VeteranUserCareerInterestID INT 
		SELECT @VeteranUserCareerInterestID = VeteranUserCareerInterestID
			FROM VeteranUserCareerInterest WITH (NOLOCK) WHERE UserID = @UserID

		-- - -- - - - End of Set value-- - --- -- - - -- -- 

		-- -- - -- Header Info--- - -- - - 
		exec Usp_Get_Candidate_HeaderInfo @CandidateID=@CandidateID
		--- - ---End of header- -- - -- 
		

		SELECT ms.VeteranUserCareerInterestID
				,UserID
				,MinCompensation = CAST(MinCompensation AS decimal)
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
				,VeteranUserCareerInterestRightPositionID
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
			FROM VeteranUserCareerInterest ms WITH (NOLOCK)
				left JOIN VeteranUserCareerInterestRightPosition RP	 WITH(NOLOCK) 
				ON RP.VeteranUserCareerInterestID = ms.VeteranUserCareerInterestID
			 WHERE UserID=@UserID

		SELECT VeteranUserCareerInterestJobRequireID,
				VeteranUserCareerInterestID,
				TypeOfPosition,
				TypeOfIndustry
			 FROM VeteranUserCareerInterestJobRequire WITH(NOLOCK) WHERE VeteranUserCareerInterestID = @VeteranUserCareerInterestID

		SELECT VeteranUserCareerInterestFormOfEmploymentID
				,VeteranUserCareerInterestID,
				vv.JobTypeID 
				,jtm.JobTypeText
			FROM VeteranUserCareerInterestFormOfEmployment vv WITH(NOLOCK) 
			left join JobTypeMaster jtm on 
			jtm.JobTypeID=case when vv.JobTypeID=1 then 2 else 
				case when vv.JobTypeID=2 then 4 else 3 end end 
			WHERE VeteranUserCareerInterestID = @VeteranUserCareerInterestID

			SELECT VeteranUserCareerInterestFindEmploymentID,
					VeteranUserCareerInterestID
					,CM.CityID
					,CityName=cm.CityName+ISNULL('('+SM.StateShortName+')','') 
					,SM.StateID
					,SM.StateName
				FROM VeteranUserCareerInterestFindEmployment VCI WITH(NOLOCK)
					inner JOIN CityMaster CM WITH(NOLOCK) ON CM.CityID = VCI.CityID
					inner join StateMaster SM WITH(NOLOCK) ON SM.StateID = CM.StateID
					WHERE VeteranUserCareerInterestID = @VeteranUserCareerInterestID
			union all 
				SELECT VeteranUserCareerInterestFindEmploymentID,
					VeteranUserCareerInterestID
					,VCI.CityID
					,CityName=NULL
					,SM.StateID
					,SM.StateName
				FROM VeteranUserCareerInterestFindEmployment VCI WITH(NOLOCK)
					inner join StateMaster SM WITH(NOLOCK) ON SM.StateID = VCI.StateID
				WHERE VeteranUserCareerInterestID = @VeteranUserCareerInterestID and CityID is null
			 


			SELECT VeteranUserCareerInterestNotWillingToMoveID,
					VeteranUserCareerInterestID
					,CM.CityID
					,CityName=cm.CityName+ISNULL('('+SM.StateShortName+')','') 
					,SM.StateID
					,SM.StateName
				FROM VeteranUserCareerInterestNotWillingtoMove VCI WITH(NOLOCK)
					inner JOIN CityMaster CM WITH(NOLOCK) ON CM.CityID = VCI.CityID
					inner join StateMaster SM WITH(NOLOCK) ON SM.StateID = CM.StateID
					WHERE VeteranUserCareerInterestID = @VeteranUserCareerInterestID
			UNION ALL 
				SELECT VeteranUserCareerInterestNotWillingToMoveID,
					VeteranUserCareerInterestID
					,VCI.CityID
					,CityName=NULL
					,SM.StateID
					,SM.StateName
				FROM VeteranUserCareerInterestNotWillingtoMove VCI WITH(NOLOCK)
					inner join StateMaster SM WITH(NOLOCK) ON SM.StateID = VCI.StateID
				WHERE VeteranUserCareerInterestID = @VeteranUserCareerInterestID and CityID is null			 
		

	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

