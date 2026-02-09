---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
CREATE PROCEDURE [Usp_IU_VendorMaster_Subcontractor] 
/*
	Author		:	HARESH KYADA 
	Created date:	19-JAN-2016
	Description	:	VendorMaster_Subcontractor dtl...
 	Parameters	:	EXEC	 [dbo].[Usp_IU_VendorMaster_Subcontractor]
							@VendorID  = 0,
							@SubContractor =  NULL 
*/
(@VendorID INT = 0,
@SubContractor VARCHAR(1000) = NULL)
AS

BEGIN
  BEGIN TRY
    SET NOCOUNT ON

    DECLARE @min INT
    DECLARE @max INT
    DECLARE @SubID INT
    DECLARE @tblSubcontractor TABLE
        (
          rowId INT,
          SubID INT
        )

    INSERT INTO @tblSubcontractor
    SELECT *
    FROM DelimitedSplit8K(@SubContractor, ',')
	where item <>''

    SELECT @min = MIN(rowid), @max = MAX(rowid)
    FROM @tblSubcontractor

    DELETE FROM VendorAsSubContractor
    WHERE VendorID = @VendorID
      AND ClientID NOT IN
      (
        SELECT SubID
        FROM @tblSubcontractor
      )

    WHILE (@min <= @max)
      BEGIN
        SELECT @SubID = SubID
        FROM @tblSubcontractor
        WHERE rowId = @min

        IF (@SubID <> 0)
          BEGIN
            IF NOT EXISTS(SELECT 1 FROM VendorAsSubContractor  WITH(NOLOCK) WHERE ClientID = @SubID
                  AND VendorID = @VendorID)
              BEGIN
                INSERT INTO VendorAsSubContractor(ClientID,VendorID)
                SELECT @SubID,@VendorID
              END

          END

        SET @min = @min + 1
      END
  END TRY
  BEGIN CATCH
    EXEC uspErrorHandling
  END CATCH;
END

GO

