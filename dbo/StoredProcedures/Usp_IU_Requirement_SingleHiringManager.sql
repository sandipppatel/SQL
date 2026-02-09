CREATE PROCEDURE [Usp_IU_Requirement_SingleHiringManager] 
/*
	Author		:	HARESH KYADA
	Created date:	31-Aug-2014
	Description	:	Requirement Hirring Manager dtl...
 	Parameters	:	EXEC	 [dbo].[Usp_IU_Requirement_SingleHiringManager]
							@RequirementID  = 115225 ,
							@HiringManagerID =  NULL 
*/
(@RequirementID INT = 0,
@HiringManagerID INT=0)
AS

BEGIN
  BEGIN TRY
    SET NOCOUNT ON
		IF (@HiringManagerID <> 0 AND @RequirementID<>0)
			BEGIN
				IF NOT EXISTS
				(
					SELECT 1
					FROM RequirementHiringManagerTxn  WITH(NOLOCK)
					WHERE ClientHiringManagerID = @HiringManagerID
					AND RequirementID = @RequirementID
				)
				BEGIN
					INSERT INTO RequirementHiringManagerTxn(ClientHiringManagerID,RequirementID)
						SELECT @HiringManagerID,@RequirementID
				END
			END
    SELECT 1 AS SUCCESS
  END TRY
  BEGIN CATCH
		EXEC uspErrorHandling
  END CATCH;
END

GO

