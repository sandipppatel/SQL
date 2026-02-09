
CREATE PROCEDURE [Beta_usp_GetSkillsByNames]
    @SkillNames NVARCHAR(MAX) = NULL,
    @CompanyID INT = 0
AS
BEGIN
    SET NOCOUNT ON;

    BEGIN TRY
        -- Validate input
        IF @SkillNames IS NULL OR LTRIM(RTRIM(@SkillNames)) = ''
        BEGIN
            RAISERROR('Skill name list must not be null or empty.', 16, 1);
            RETURN;
        END

        -- Step 1: Parse input into DISTINCT list
        ;WITH SkillList AS (
            SELECT DISTINCT TRIM(value) AS SkillName
            FROM STRING_SPLIT(@SkillNames, ',')
            WHERE TRIM(value) <> ''
        )

        -- Step 2: Insert only new (not found) skills into SkillMaster
        INSERT INTO dbo.SkillMaster (SkillName, CompanyID)
        SELECT 
            SL.SkillName,
            @CompanyID
        FROM 
            SkillList SL
        LEFT JOIN 
            dbo.SkillMaster SM
            ON SL.SkillName COLLATE SQL_Latin1_General_CP1_CI_AS = 
               SM.SkillName COLLATE SQL_Latin1_General_CP1_CI_AS
        WHERE 
            SM.SkillID IS NULL;

        -- Step 3: Return all now existing (matched + inserted) skills
      ;WITH SkillList AS (
    SELECT DISTINCT TRIM(value) AS SkillName
    FROM STRING_SPLIT(@SkillNames, ',')
    WHERE TRIM(value) <> ''
),
MatchedSkills AS (
    SELECT 
        SM.SkillID,
        SM.SkillName,
        SM.CompanyID,
        ROW_NUMBER() OVER (PARTITION BY SM.SkillName ORDER BY SM.SkillID) AS RowNum
    FROM 
        SkillList SL
    INNER JOIN 
        dbo.SkillMaster SM
        ON SL.SkillName COLLATE SQL_Latin1_General_CP1_CI_AS = 
           SM.SkillName COLLATE SQL_Latin1_General_CP1_CI_AS
    WHERE SM.CompanyID = @CompanyID
)
SELECT 
    SkillID,
    SkillName,
    CompanyID
FROM 
    MatchedSkills
WHERE 
    RowNum = 1;


    END TRY

    BEGIN CATCH
       EXEC uspErrorHandling
    END CATCH
END

GO

