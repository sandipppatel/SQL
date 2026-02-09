CREATE PROCEDURE [dbo].[USP_SC_IU_CandidateFlag]  
(
    @CandidateID INT = 0,
    @FlagID INT = 0,
    @Comment VARCHAR(MAX) = NULL,
    @CompanyID TINYINT = 0,
    @ReasonType TINYINT = 0  -- 1 = Insert, 2 = Delete
)
AS
BEGIN
    BEGIN TRY
        SET NOCOUNT ON;

        IF (@CandidateID <> 0 AND @FlagID <> 0)
        BEGIN
            IF (@ReasonType = 1)
            BEGIN
                -- Insert logic
                IF NOT EXISTS (
                    SELECT 1 
                    FROM CandidateFlag WITH (NOLOCK)
                    WHERE FlagID = @FlagID
                      AND CandidateID = @CandidateID
                      AND CompanyID = @CompanyID
                )
                BEGIN
                    INSERT INTO CandidateFlag (
                        CandidateID,
                        FlagID,
                        Comment,
                        CompanyID
                    )
                    VALUES (
                        @CandidateID,
                        @FlagID,
                        @Comment,
                        @CompanyID
                    );
                END
                SELECT 1 AS SUCCESS;
            END

            ELSE IF (@ReasonType = 2)
            BEGIN
                -- Delete logic
                IF EXISTS (
                    SELECT 1 
                    FROM CandidateFlag WITH (NOLOCK)
                    WHERE CandidateID = @CandidateID
                      AND FlagID = @FlagID
                      AND CompanyID = @CompanyID
                )
                BEGIN
                    DELETE FROM CandidateFlag
                    WHERE CandidateID = @CandidateID
                      AND FlagID = @FlagID
                      AND CompanyID = @CompanyID;
                END
                SELECT 1 AS SUCCESS;
            END

            ELSE
            BEGIN
                -- Invalid ReasonType
                SELECT -1 AS SUCCESS;
            END
        END
        ELSE
        BEGIN
            SELECT 0 AS SUCCESS;
        END

        SET NOCOUNT OFF;
    END TRY
    BEGIN CATCH
        EXEC dbo.uspErrorHandling;
        SELECT 0 AS SUCCESS;
    END CATCH
END

GO

