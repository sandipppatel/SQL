CREATE PROCEDURE [usp_Requirement_HiringManager] 
/*
	Author		:	Nehal and Haresh and Nikita
	Created date:	31-Aug-2014
	Description	:	Requirement Hirring Manager dtl...
 	Parameters	:	EXEC	 [dbo].[usp_Requirement_HiringManager]
							@RequirementID  = 115225 ,
							@ManagerIDs =  NULL 
*/
(@RequirementID INT = 0,
@ManagerIDs VARCHAR(MAX) = NULL)
AS

BEGIN
  BEGIN TRY
    SET NOCOUNT ON

    --SET @ManagerIDs = SUBSTRING(@ManagerIDs, 0, LEN(@ManagerIDs))

	
--declare @charInx int

--set @charInx=CHARINDEX(',', REVERSE(@ManagerIDs))

--if @charInx=1
--	begin
--		 set @ManagerIDs=reverse(STUFF(REVERSE(@ManagerIDs), 1, 1, ''))
--	end


    DECLARE @min INT
    DECLARE @max INT
    DECLARE @HiringManagerID INT
    DECLARE @tblhiringmanager TABLE
        (
          rowId INT,
          hiringid INT
        )

    INSERT INTO @tblhiringmanager
    SELECT *
    FROM DelimitedSplit8K(@ManagerIDs, ',')  where item<>0

    SELECT @min = MIN(rowid), @max = MAX(rowid)
    FROM @tblhiringmanager

    DELETE FROM RequirementHiringManagerTxn
    WHERE RequirementID = @RequirementID
      AND ClientHiringManagerID NOT IN
      (
        SELECT hiringID
        FROM @tblhiringmanager
      )

    WHILE (@min <= @max)
      BEGIN
        SELECT @HiringManagerID = hiringID
        FROM @tblhiringmanager
        WHERE rowId = @min

        IF (@HiringManagerID <> 0)
          BEGIN

            IF NOT EXISTS
              (
                SELECT *
                FROM RequirementHiringManagerTxn  WITH(NOLOCK)
                WHERE ClientHiringManagerID = @HiringManagerID
                  AND RequirementID = @RequirementID
              )
              BEGIN
                INSERT INTO RequirementHiringManagerTxn(ClientHiringManagerID,RequirementID)
                SELECT @HiringManagerID,
                       @RequirementID
              END

          END

        SET @min = @min + 1
      END
    SELECT 1 AS SUCCESS
  END TRY
  BEGIN CATCH
    EXEC uspErrorHandling
  END CATCH;
END

GO

