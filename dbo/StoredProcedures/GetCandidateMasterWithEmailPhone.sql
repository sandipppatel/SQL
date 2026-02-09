CREATE PROCEDURE [dbo].[GetCandidateMasterWithEmailPhone]
AS
BEGIN
    SET NOCOUNT ON;

    SELECT TOP 10 *
    FROM CandidateMaster
    WHERE Email IS NOT NULL
      AND (
           Mobile IS NOT NULL
           OR Home IS NOT NULL
           OR Work IS NOT NULL
           OR OtherPhoneNumber IS NOT NULL
          );
END;

GO

