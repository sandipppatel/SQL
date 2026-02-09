CREATE PROCEDURE [dbo].[Usp_IU_CandidateExperienceLevel]
-- =====================================================================
-- Author:		Hrishikesh Nangare
-- Create date: 04-11-2025
-- Description:	Get Insert-Update Candidate Experience Level Data
-- EXEC Usp_IU_CandidateExperienceLevel
-- =====================================================================
@CandidateID INT,
@ExperienceID INT
AS
BEGIN
    SET NOCOUNT ON;

    BEGIN TRY
        DECLARE @Result INT = 0;

        IF EXISTS (
            SELECT 1 
            FROM CandidateExperienceLevel 
            WHERE CandidateID = @CandidateID
        )
        BEGIN
            UPDATE CandidateExperienceLevel
            SET 
                ExperienceID = @ExperienceID,
                ModifiedDate = GETDATE(),
                ModifiedBy = @CandidateID
            WHERE CandidateID = @CandidateID;

            SET @Result = 1;
        END
        ELSE
        BEGIN
            INSERT INTO CandidateExperienceLevel
            (
                CandidateID,
                ExperienceID,
                CreatedDate,
                CreatedBy
            )
            VALUES
            (
                @CandidateID,
                @ExperienceID,
                GETDATE(),
                @CandidateID
            );

            --SET @Result = SCOPE_IDENTITY();
            SET @Result = @@IDENTITY;
        END

        SELECT @Result AS Result;
    END TRY
    BEGIN CATCH
        EXEC uspErrorHandling;
    END CATCH
END

GO

