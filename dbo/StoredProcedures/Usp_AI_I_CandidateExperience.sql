CREATE PROCEDURE [Usp_AI_I_CandidateExperience]
	-- =============================================
	-- Author: Sandip Patel.
	-- Create date	: 12-05-16
	-- Description	: Candidate Experience store in Table.
	-- Parameters	: Exec [dbo].[Usp_AI_I_CandidateExperience]
	--Change History 
	--Sr.No   Name            Date              Reason                  Change
	--1)    Sunil Jadhav     04 july 2022     AI Team request         Added @SkillsID
	--2)    Sunil Jadhav     26 july 2022     AI Team request         Added @ExperienceType
	-- =============================================
	@CandidateID INT = 0,
	@Time_Period varchar(50)=NULL,
	@JobTitle  varchar(150)=NULL,
	@Organization varchar(500)=NULL,
	@Location varchar(250)=NULL,
	@YearsOfExperience decimal(5,2)=NULL,
	@SkillsID VARCHAR (MAX)=NULL,
	@ExperienceType varchar (50)=NULL
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

	INSERT INTO CandidateExperience(CandidateID,TimePeriod,YearsOfExperience,JobTitle,Organization,Location,SkillsID,ExperienceType)
	 VALUES (@CandidateID,@Time_Period,@YearsOfExperience,@JobTitle,@Organization,@Location,@SkillsID,@ExperienceType)
	
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

