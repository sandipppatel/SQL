

CREATE PROCEDURE [Usp_Import_IU_VeteranUserAdditionalSkill] 
	-- =============================================
	-- Author		: HARESH KYADA
	-- Create date	: 20-02-2017
	-- Description	: Insert or update import  VeteranUserAdditionalSkill for individual
	-- Parameters	: Exec [Usp_Import_IU_VeteranUserAdditionalSkill]
	-- =============================================
	@VeteranUserAdditionalSkillID INT = 0
	,@UserID INT = 0
	,@IsMemberOfOrg BIT = NULL
	,@IsSpeakAnyForeignLanguages BIT = NULL
	,@VeteranUserAdditionalSkillMemberOfOrgTvp [VeteranUserAdditionalSkillMemberOfOrgType] READONLY
	,@VeteranUserAdditionalSkillDetailTvp VeteranUserAdditionalSkillDetailType READONLY
	,@VeteranUserAdditionalSkillForeignLangTvp VeteranUserAdditionalSkillForeignLangType READONLY
	,@VeteranUserAdditionalAreaOfInterestTvp VeteranUserAdditionalAreaOfInterestType READONLY
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT = 0

		IF @VeteranUserAdditionalSkillID=0 OR @VeteranUserAdditionalSkillID IS NULL
			SELECT @VeteranUserAdditionalSkillID=VeteranUserAdditionalSkillID 
				FROM VeteranUserAdditionalSkill WITH (NOLOCK)
				WHERE   UserID =@UserID


		IF @UserID IS NOT NULL
			OR @UserID > 0
		BEGIN
			IF (NOT EXISTS (
						SELECT 1
						FROM VeteranUserAdditionalSkill WITH (NOLOCK)
						WHERE UserID = @UserID
					)
				)
				BEGIN
					INSERT INTO [dbo].[VeteranUserAdditionalSkill] (
						UserID
						,CreatedDate
						,IsMemberOfOrg
						,IsSpeakAnyForeignLanguages
						)
					VALUES (
						@UserID
						,GETDATE()
						,@IsMemberOfOrg
						,@IsSpeakAnyForeignLanguages
						)

					SET @VeteranUserAdditionalSkillID = IDENT_CURRENT('VeteranUserAdditionalSkill')
				END
			ELSE
				BEGIN
					UPDATE [dbo].[VeteranUserAdditionalSkill]
					SET IsMemberOfOrg=@IsMemberOfOrg
						,IsSpeakAnyForeignLanguages=@IsSpeakAnyForeignLanguages
					WHERE UserID = @UserID
				END

			IF (@VeteranUserAdditionalSkillID <> 0)
				BEGIN 
				-- Table [VeteranUserAdditionalSkillMemberOfOrg]
				IF @IsMemberOfOrg = 1
					BEGIN
						SET IDENTITY_INSERT VeteranUserAdditionalSkillMemberOfOrg ON

						DELETE VeteranUserAdditionalSkillMemberOfOrg WHERE 
							VeteranUserAdditionalSkillMemberOfOrgID NOT IN (SELECT VeteranUserAdditionalSkillMemberOfOrgID
								FROM @VeteranUserAdditionalSkillMemberOfOrgTvp)

						
						UPDATE [dbo].VeteranUserAdditionalSkillMemberOfOrg
							SET [OrgName] = a.OrgName
								,CapacityToVolunteer = a.CapacityToVolunteer
								,ServicePerformed  = a.ServicePerformed
								,AwardReceiveFromOrg = a.AwardReceiveFromOrg
							FROM @VeteranUserAdditionalSkillMemberOfOrgTvp a
								WHERE a.VeteranUserAdditionalSkillMemberOfOrgID = VeteranUserAdditionalSkillMemberOfOrg.VeteranUserAdditionalSkillMemberOfOrgID
						
							
						 INSERT INTO [dbo].[VeteranUserAdditionalSkillMemberOfOrg]
							   (VeteranUserAdditionalSkillMemberOfOrgID
								,[VeteranUserAdditionalSkillID]
								,[OrgName]
								,[CapacityToVolunteer]
								,[ServicePerformed]
								,[AwardReceiveFromOrg])
							SELECT A.VeteranUserAdditionalSkillMemberOfOrgID
								,@VeteranUserAdditionalSkillID
								,a.OrgName
								,a.CapacityToVolunteer
								,a.ServicePerformed
								,a.AwardReceiveFromOrg
							FROM @VeteranUserAdditionalSkillMemberOfOrgTvp a
							WHERE a.VeteranUserAdditionalSkillMemberOfOrgID NOT IN
								(SELECT VeteranUserAdditionalSkillMemberOfOrgID
								 FROM VeteranUserAdditionalSkillMemberOfOrg WITH(NOLOCK)
									 WHERE VeteranUserAdditionalSkillID=@VeteranUserAdditionalSkillID)
							
						SET IDENTITY_INSERT VeteranUserAdditionalSkillMemberOfOrg OFF
					END
				ELSE
					BEGIN
						DELETE FROM VeteranUserAdditionalSkillMemberOfOrg 
							WHERE VeteranUserAdditionalSkillID=@VeteranUserAdditionalSkillID
					END


				
				--- Table VeteranUserAdditionalSkillForeignLang
				IF  @IsSpeakAnyForeignLanguages = 1 
					BEGIN
						SET IDENTITY_INSERT VeteranUserAdditionalSkillForeignLang ON

						DELETE VeteranUserAdditionalSkillForeignLang WHERE 
							VeteranUserAdditionalSkillForeignLangID NOT IN (SELECT VeteranUserAdditionalSkillForeignLangID
								FROM @VeteranUserAdditionalSkillForeignLangTvp)


						UPDATE [dbo].VeteranUserAdditionalSkillForeignLang
							SET [LanguageName] = a.[LanguageName]
								,[Dialect] = a.[Dialect]
								,[ProficiencyInSpeakingID] = a.[ProficiencyInSpeakingID]
								,[ProficiencyInWrittingID] = a.[ProficiencyInWrittingID]
								,[ProficiencyInReadingID] = a.[ProficiencyInReadingID]
								,[ProficiencyInTranslationID] = a.[ProficiencyInTranslationID]
							FROM @VeteranUserAdditionalSkillForeignLangTvp a
							WHERE a.VeteranUserAdditionalSkillForeignLangID = VeteranUserAdditionalSkillForeignLang.VeteranUserAdditionalSkillForeignLangID


						INSERT INTO [dbo].[VeteranUserAdditionalSkillForeignLang]
								   (VeteranUserAdditionalSkillForeignLangID
									,[VeteranUserAdditionalSkillID]
									,[LanguageName]
									,[Dialect]
									,[ProficiencyInSpeakingID]
									,[ProficiencyInWrittingID]
									,[ProficiencyInReadingID]
									,[ProficiencyInTranslationID])
								SELECT 
									VeteranUserAdditionalSkillForeignLangID
									,@VeteranUserAdditionalSkillID
									,a.[LanguageName]
									,a.[Dialect]
									,a.[ProficiencyInSpeakingID]
									,a.[ProficiencyInWrittingID]
									,a.[ProficiencyInReadingID]
									,a.[ProficiencyInTranslationID]
							FROM @VeteranUserAdditionalSkillForeignLangTvp a
							WHERE a.VeteranUserAdditionalSkillForeignLangID NOT IN
								(SELECT VeteranUserAdditionalSkillForeignLangID
								 FROM VeteranUserAdditionalSkillForeignLang WITH(NOLOCK)
									 WHERE VeteranUserAdditionalSkillID=@VeteranUserAdditionalSkillID)
				 	
						SET IDENTITY_INSERT VeteranUserAdditionalSkillForeignLang OFF					
					END
				ELSE
					BEGIN
						DELETE FROM VeteranUserAdditionalSkillForeignLang 
							WHERE VeteranUserAdditionalSkillID=@VeteranUserAdditionalSkillID
					END


				--- Table VeteranUserAdditionalSkillDetail
				SET IDENTITY_INSERT VeteranUserAdditionalSkillDetail ON

				DELETE [VeteranUserAdditionalSkillDetail] WHERE 
					VeteranUserAdditionalSkillDetailID NOT IN (SELECT VeteranUserAdditionalSkillDetailID
						FROM @VeteranUserAdditionalSkillDetailTvp)

				UPDATE [dbo].VeteranUserAdditionalSkillDetail
					SET Hobby = a.Hobby
						,ProficiencyID = a.ProficiencyID
					FROM @VeteranUserAdditionalSkillDetailTvp a
						WHERE a.VeteranUserAdditionalSkillDetailID = VeteranUserAdditionalSkillDetail.VeteranUserAdditionalSkillDetailID
					 	
				
				INSERT INTO [dbo].[VeteranUserAdditionalSkillDetail]
						   (VeteranUserAdditionalSkillDetailID
							,[VeteranUserAdditionalSkillID]
						   ,[Hobby]
						   ,[ProficiencyID])
					SELECT a.VeteranUserAdditionalSkillDetailID 
						,@VeteranUserAdditionalSkillID
						,a.Hobby
						,a.ProficiencyID
					FROM @VeteranUserAdditionalSkillDetailTvp a
					WHERE a.VeteranUserAdditionalSkillDetailID NOT IN
							(SELECT VeteranUserAdditionalSkillDetailID
							 FROM VeteranUserAdditionalSkillDetail WITH(NOLOCK)
								 WHERE VeteranUserAdditionalSkillID=@VeteranUserAdditionalSkillID)
				
						
				SET IDENTITY_INSERT VeteranUserAdditionalSkillDetail OFF
				


				--- Table VeteranUserAdditionalAreaOfInterest
				SET IDENTITY_INSERT VeteranUserAdditionalAreaOfInterest ON

				DELETE VeteranUserAdditionalAreaOfInterest WHERE 
					VeteranUserAdditionalAreaOfInterestID NOT IN (SELECT VeteranUserAdditionalAreaOfInterestID
						FROM @VeteranUserAdditionalAreaOfInterestTvp)
				
				UPDATE [dbo].VeteranUserAdditionalAreaOfInterest
					SET [AdditionalAreaOfInterest] = a.[AdditionalAreaOfInterest]
					FROM @VeteranUserAdditionalAreaOfInterestTvp a
						WHERE a.VeteranUserAdditionalAreaOfInterestID = VeteranUserAdditionalAreaOfInterest.VeteranUserAdditionalAreaOfInterestID

				
				INSERT INTO [dbo].[VeteranUserAdditionalAreaOfInterest]
					(VeteranUserAdditionalAreaOfInterestID
					,[VeteranUserAdditionalSkillID]
					,[AdditionalAreaOfInterest])

				SELECT A.VeteranUserAdditionalAreaOfInterestID 
					,@VeteranUserAdditionalSkillID
					,a.[AdditionalAreaOfInterest]
					FROM @VeteranUserAdditionalAreaOfInterestTvp a
					WHERE a.AdditionalAreaOfInterest IS NOT NULL 
						AND a.AdditionalAreaOfInterest<>''
						AND a.VeteranUserAdditionalAreaOfInterestID  
							NOT IN (SELECT VeteranUserAdditionalAreaOfInterestID
								 FROM [VeteranUserAdditionalAreaOfInterest] WITH(NOLOCK)
									 WHERE VeteranUserAdditionalSkillID=@VeteranUserAdditionalSkillID)
				 
				
				SET IDENTITY_INSERT VeteranUserAdditionalAreaOfInterest ON
				
				--DELETE FROM VeteranUserAdditionalAreaOfInterest
				--			WHERE VeteranUserAdditionalAreaOfInterestID IN(
				--			SELECT VeteranUserAdditionalAreaOfInterestID FROM 
				--			VeteranUserAdditionalAreaOfInterest WHERE VeteranUserAdditionalSkillID=@VeteranUserAdditionalSkillID
				--			AND AdditionalAreaOfInterest IS NULL)					 
				 
				END
		END
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

