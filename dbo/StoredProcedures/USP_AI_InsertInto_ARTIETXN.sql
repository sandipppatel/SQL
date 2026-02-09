CREATE PROCEDURE [USP_AI_InsertInto_ARTIETXN]
--==========================================================
-- Author          : Jeevanshu Dua
-- Create date     : Mar 06 2023
-- Description     : Insert into CandidateCategory table
-- Parameters      :EXEC [USP_AI_InsertInto_ARTIETXN] @RequirementID = 48422
--==========================================================
-- Change History 
-- SR.No    Changed By        Date         Reason
--==========================================================
@RequirementID INT = 0,
@ARTIETXNID    DATETIME = ''
AS
BEGIN
    BEGIN TRY
        SET NOCOUNT ON;
        DECLARE @TXNTimeID DATETIME = ' ';
        IF NOT EXISTS (SELECT 1 FROM ARTIETXN WITH (NOLOCK) WHERE RequirementID = @RequirementID)
        BEGIN
            INSERT INTO ARTIETXN
                (
                    RequirementID,
                    TXNTime
                )
            VALUES
                (
                    @RequirementID,
                    GETDATE()
                );
            SET @ARTIETXNID = IDENT_CURRENT('ARTIETXN');
        END
		SELECT @ARTIETXNID AS ARTIETXNID 
 
    END TRY
    BEGIN CATCH
        EXEC dbo.uspErrorHandling;
    END CATCH;
END;

GO

