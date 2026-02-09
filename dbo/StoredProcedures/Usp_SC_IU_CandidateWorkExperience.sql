
CREATE PROCEDURE[Usp_SC_IU_CandidateWorkExperience]
---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------

-- =============================================
-- Author:		Suchit Khunt
-- Create date: 15-03-2021
-- Description:	Add/Update records for the candidate work experience
-- EXEX [Usp_Web_IU_CandidateWorkExperience] 0, 0, 
-- =============================================
 @CandidatePastEmploymentID AS INT = 0,
@CandidateID AS INT = 0,
@StartDate AS DATETIME = NULL,
@EmployerName AS VARCHAR(500) = NULL,
@EndDate AS DATETIME = NULL,
@JobTitle AS VARCHAR(500) = NULL,
@IsCurrentlyWorkingHere AS BIT = 0,
@IsActive AS BIT = 1
AS
BEGIN
	SET NOCOUNT ON;
	BEGIN TRY
		IF NOT EXISTS (SELECT TOP 1
					*
				FROM CandidatePastEmployment CPE WITH (NOLOCK)
				WHERE CPE.CandidatePastEmploymentID = @CandidatePastEmploymentID)
		BEGIN
			BEGIN TRANSACTION;
			INSERT INTO [dbo].[CandidatePastEmployment] ([CandidateID]
			, [startdate]
			, [EmployerName]
			, [enddate]
			, [JobTitle]
			, [IsCurrentlyWorkingHere]
			, [IsActive])
				VALUES (@CandidateID, @StartDate, @EmployerName, @EndDate, @JobTitle, @IsCurrentlyWorkingHere, @IsActive)
			COMMIT TRANSACTION;
			SET @CandidatePastEmploymentID = IDENT_CURRENT('CandidatePastEmployment');
		END;
		ELSE
		BEGIN
			UPDATE [dbo].[CandidatePastEmployment]
			SET [EmployerName] = @EmployerName
			   ,[startdate] = @StartDate
			   ,[enddate] = @EndDate
			   ,[IsActive] = @IsActive
			   ,[JobTitle] = @JobTitle
			   ,[IsCurrentlyWorkingHere] = @IsCurrentlyWorkingHere
			WHERE CandidatePastEmploymentID = @CandidatePastEmploymentID
		END;
		SELECT
			@CandidatePastEmploymentID;
	END TRY
	BEGIN CATCH
		IF @@trancount > 0
			ROLLBACK TRANSACTION;
		EXEC uspErrorHandling;
	END CATCH;
	SET NOCOUNT OFF;
END
--BEGIN
--	SET NOCOUNT ON;
--	BEGIN TRY
--		BEGIN TRANSACTION;
--		INSERT INTO [dbo].[CandidatePastEmployment]
--           ([CandidateID] 
--		   ,[StartDate] 
--		   ,[EmployerName]           
--           ,[EndDate]             
--           ,[JobTitle]          
--           ,[IsCurrentlyWorkingHere]
--		   ,[IsActive])
--			SELECT
--				tt.CandidateId,
--				tt.StartDate,
--				tt.Company,				
--				tt.EndDate,	
--				tt.JobTitle,
--				tt.IsCurrentlyWorkingHere,							
--				1
--			FROM @SC_CandidatePastEmploymentTblType tt
--		COMMIT TRANSACTION;
--	END TRY
--	BEGIN CATCH
--		IF @@trancount > 0
--			ROLLBACK TRANSACTION;
--		EXEC uspErrorHandling;
--	END CATCH;
--	SET NOCOUNT OFF;
--END

GO

