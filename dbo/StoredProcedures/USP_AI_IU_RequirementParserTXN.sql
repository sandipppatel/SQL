


CREATE PROCEDURE [USP_AI_IU_RequirementParserTXN]
--==========================================================
-- Author          : Jeevanshu Dua
-- Create date     : Mar 06 2023
-- Description     : Insert into RequirementParserTXN table
-- Parameters      : EXEC [USP_AI_IU_RequirementParserTXN] @RequirementID = 47416
--==========================================================
-- Change History 
-- SR.No    Changed By        Date         Reason
--==========================================================
@RequirementID INT = 0,
@RequirementParserTXNID INT = 0 OUTPUT
AS
BEGIN
    BEGIN TRY
        SET NOCOUNT ON;
        DECLARE @TXNTime DATETIME = ' ';
        IF NOT EXISTS (SELECT 1 FROM RequirementParserTXN WITH (NOLOCK) WHERE RequirementID = @RequirementID)
        BEGIN
            INSERT INTO RequirementParserTXN
                    (
                        RequirementID,
                        TXNTime
                    )
            VALUES
                    (
                        @RequirementID,
                        GETDATE()
                    );
            SET @RequirementParserTXNID = SCOPE_IDENTITY();
        END
        ELSE
        BEGIN
            SET @RequirementParserTXNID = (SELECT RequirementParserTXNID FROM RequirementParserTXN WITH (NOLOCK) WHERE RequirementID = @RequirementID);
        END
 SELECT @RequirementParserTXNID 
    END TRY
    BEGIN CATCH
        EXEC dbo.uspErrorHandling;
    END CATCH;
END;

GO

