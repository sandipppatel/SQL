
CREATE PROCEDURE [usp_Company_BusinessType] 
/*
Author		:	Nehal & Haresh & Nikita
Updated ON.	:	20/08/2015
Description :	Company Bussiness Type
Parameter	:	exec [usp_Company_BusinessType]  @CompanyID = 1,
				@BusinessTypeIDs = NULL
*/
(@CompanyID INT = 0,
@BusinessTypeIDs VARCHAR(MAX) = NULL)
AS
BEGIN
  BEGIN TRY
    SET NOCOUNT ON

    --set @BusinessTypeIDs=SUBSTRING(@BusinessTypeIDs,0,len(@BusinessTypeIDs))
    DECLARE @min INT
    DECLARE @max INT
    DECLARE @BusinessTypeID INT
    DECLARE @TblBusinessType TABLE
        (
          rowId INT,
          BusinessTypeID INT
        )

    INSERT INTO @TblBusinessType
    SELECT *
    FROM DelimitedSplit8K(@BusinessTypeIDs, ',')

    SELECT @min = MIN(rowid),  @max = MAX(rowid)
    FROM @TblBusinessType
    --SELECT @max = MAX(rowid)
    --FROM @TblBusinessType

    DELETE FROM CompanyBusinessTypeTxn
    WHERE CompanyID = @CompanyID
      AND BusinessTypeID NOT IN
      (
        SELECT BusinessTypeID
        FROM @TblBusinessType
      )

    WHILE (@min <= @max)
      BEGIN
        SELECT @BusinessTypeID = BusinessTypeID
        FROM @TblBusinessType
        WHERE rowId = @min

        IF NOT EXISTS
          (
            SELECT *
            FROM CompanyBusinessTypeTxn  WITH(NOLOCK)
            WHERE BusinessTypeID = @BusinessTypeID
              AND CompanyID = @CompanyID
          )
          BEGIN
            INSERT INTO CompanyBusinessTypeTxn(BusinessTypeID,CompanyID)
            SELECT @BusinessTypeID,
                   @CompanyID
          END

        SET @min = @min + 1
      END

   -- SELECT 0 AS SUCCESS
    SET NOCOUNT OFF

  END TRY
  BEGIN CATCH
    EXEC uspErrorHandling
  END CATCH

END

GO

