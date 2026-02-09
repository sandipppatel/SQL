CREATE PROCEDURE [Usp_Get_Candidate_ReferralSheet_AdditionalSkillInfo]
	-- =============================================
	-- Author		: Haresh Kyada
	-- Create date	: 22-02-2017
	-- Peremeters	: get the candidate referral info
	--	Exec Usp_Get_Candidate_ReferralSheet_AdditionalSkillInfo 
	-- ===========================================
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

		
		
		DECLARE @VeteranUserAdditionalSkillID INT 
		SELECT @VeteranUserAdditionalSkillID = VeteranUserAdditionalSkillID
			FROM VeteranUserAdditionalSkill WITH (NOLOCK) WHERE UserID = @UserID


		-- - -- - - - End of Set value-- - --- -- - - -- -- 

		-- -- - -- Header Info--- - -- - - 
		exec Usp_Get_Candidate_HeaderInfo @CandidateID=@CandidateID
		--- - ---End of header- -- - -- 
		
			
			SELECT VeteranUserAdditionalSkillID
					,UserID
					,IsMemberOfOrg
					,IsSpeakAnyForeignLanguages
					,CreatedBy
					,CreatedDate
					FROM VeteranUserAdditionalSkill WITH (NOLOCK) WHERE UserID = @UserID

			SELECT [VeteranUserAdditionalSkillMemberOfOrgID]
				  ,[OrgName]
				  ,[CapacityToVolunteer]
				  ,[ServicePerformed]
				  ,[AwardReceiveFromOrg]
			  FROM [dbo].[VeteranUserAdditionalSkillMemberOfOrg] WITH(NOLOCK) 
				WHERE VeteranUserAdditionalSkillID = @VeteranUserAdditionalSkillID
					
 
			SELECT [VeteranUserAdditionalSkillDetailID]
				  ,[Hobby]
				  ,PM.ProficiencyID
				  ,PM.ProficiencyName 
			  FROM [dbo].[VeteranUserAdditionalSkillDetail] ASD WITH(NOLOCK)
				INNER JOIN	ProficiencyMaster PM WITH(NOLOCK) ON PM.[ProficiencyID] = ASD.ProficiencyID
			WHERE ASD.VeteranUserAdditionalSkillID = @VeteranUserAdditionalSkillID

				
 
			SELECT [VeteranUserAdditionalSkillForeignLangID]
				  ,[LanguageName]
				  ,[Dialect]
				  ,[ProficiencyInSpeakingID]
				  ,FLPS.ProficiencyName as ProficiencyInSpeaking
				  ,[ProficiencyInWrittingID]
				  ,FLPW.ProficiencyName as ProficiencyInWritting
				  ,[ProficiencyInReadingID]
				  ,FLPR.ProficiencyName as ProficiencyInReading
				  ,[ProficiencyInTranslationID]
				  ,FLPT.ProficiencyName as ProficiencyInTranslation
			  FROM [dbo].[VeteranUserAdditionalSkillForeignLang] ASFL WITH(NOLOCK)
					LEFT JOIN ProficiencyMaster FLPS WITH(NOLOCK) ON FLPS.ProficiencyID = ASFL.ProficiencyInSpeakingID
					LEFT JOIN ProficiencyMaster FLPW WITH(NOLOCK) ON FLPW.ProficiencyID = ASFL.ProficiencyInWrittingID
					LEFT JOIN ProficiencyMaster FLPR WITH(NOLOCK) ON FLPR.ProficiencyID = ASFL.ProficiencyInReadingID
					LEFT JOIN ProficiencyMaster FLPT WITH(NOLOCK) ON FLPT.ProficiencyID = ASFL.ProficiencyInTranslationID
			WHERE ASFL.VeteranUserAdditionalSkillID = @VeteranUserAdditionalSkillID
 
  
			SELECT [VeteranUserAdditionalAreaOfInterestID]
				  ,[AdditionalAreaOfInterest]
			  FROM [dbo].[VeteranUserAdditionalAreaOfInterest] AAOI WITH(NOLOCK)
			WHERE AAOI.VeteranUserAdditionalSkillID = @VeteranUserAdditionalSkillID




	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

