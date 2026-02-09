





---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
CREATE PROCEDURE [Beta_usp_IU_Requirement_HiringManager] 
/*
	Author		:	Haresh 
	Created date:	31-Aug-2014
	Description	:	Requirement Hirring Manager dtl...
 	Parameters	:	EXEC	 [dbo].[usp_IU_Requirement_HiringManager]
							@RequirementID  = 115225 ,
							@ManagerIDs =  NULL 
*/
(@RequirementID INT = 0
,@ManagerID INT=0
,@CompanyID TINYINT=0
)
AS

BEGIN
  BEGIN TRY
    SET NOCOUNT ON
    IF(@ManagerID <> 0)
		BEGIN
            IF NOT EXISTS
              (
                SELECT *
                FROM RequirementHiringManagerTxn  WITH(NOLOCK)
                WHERE RequirementID = @RequirementID
				--ClientHiringManagerID = @ManagerID AND 
              )
				BEGIN
					INSERT INTO RequirementHiringManagerTxn(ClientHiringManagerID,RequirementID,CompanyID)
					SELECT @ManagerID,@RequirementID,@CompanyID
				END
			ELSE
				BEGIN
					UPDATE RequirementHiringManagerTxn
						SET ClientHiringManagerID=@ManagerID
							WHERE RequirementID=@RequirementID
				END
		END
	ELSE
		BEGIN
			DELETE 	RequirementHiringManagerTxn WHERE RequirementID=@RequirementID
		END    
  END TRY
  BEGIN CATCH
    EXEC uspErrorHandling
  END CATCH;
END

GO

