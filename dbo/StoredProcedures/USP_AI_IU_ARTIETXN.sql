CREATE PROCEDURE [USP_AI_IU_ARTIETXN]
--==========================================================
-- Author          : Jeevanshu Dua
-- Create date     : Mar 06 2023
-- Description     : Insert into CandidateCategory table
-- Parameters      : EXEC [USP_AI_IU_ARTIETXN] @RequirementID = 47416, @ResumeMatch  = 1, @ARTIEScore = 0
--==========================================================
-- Change History 
-- SR.No    Changed By        Date         Reason
--==========================================================
--Declare
@RequirementID INT = 0,
@ResumeMatch  BIT = 0, 
@ARTIEScore BIT = 0
AS
BEGIN
    BEGIN TRY
        SET NOCOUNT ON;
        DECLARE @TXNTime DATETIME = ' ',
                @ARTIETXNID  INT = '';
        IF NOT EXISTS (SELECT 1 FROM ARTIETXN WITH (NOLOCK) WHERE RequirementID = @RequirementID)
        BEGIN
            INSERT INTO ARTIETXN
                (
                    RequirementID,
					ResumeMatchFlag,
					ARTIEScoreFlag,
                    TXNTime

                )
            VALUES
                (
                    @RequirementID,
					@ResumeMatch,
					@ARTIEScore,
                    GETDATE()
                );
            SET @ARTIETXNID = IDENT_CURRENT('ARTIETXN');
        END

IF  EXISTS (SELECT 1 FROM ARTIETXN WITH (NOLOCK) WHERE RequirementID = @RequirementID)
    BEGIN
       SELECT ARTIETXNID FROM ARTIETXN WITH (NOLOCK) WHERE RequirementID = @RequirementID
    END
ELSE 
IF NOT EXISTS (SELECT 1 FROM ARTIETXN WITH (NOLOCK) WHERE RequirementID = @RequirementID)
 BEGIN
		 SELECT @ARTIETXNID;
 END
    END TRY
    BEGIN CATCH
        EXEC dbo.uspErrorHandling;
    END CATCH;
END;

GO

