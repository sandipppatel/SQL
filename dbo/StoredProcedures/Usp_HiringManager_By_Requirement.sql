CREATE PROCEDURE [Usp_HiringManager_By_Requirement] 
/*
	Author		:	Haresh 
	Created date:	31-Aug-2014
	Description	:	Requirement Hirring Manager dtl...
 	Parameters	:	EXEC	 [dbo].[Usp_HiringManager_By_Requirement]
							@RequirementID  = 1
							
*/
@RequirementID INT = 0

AS

BEGIN
  BEGIN TRY
	 SET NOCOUNT ON
		
		--SELECT CMT.ClientHiringManagerID,CMT.ClientHiringManagerName 
		--	FROM RequirementHiringManagerTxn RHT WITH(NOLOCK)
		--		INNER JOIN ClientHiringManagerMaster CMT WITH(NOLOCK)
		--			ON CMT.ClientHiringManagerID=RHT.ClientHiringManagerID
		--		WHERE RHT.RequirementID=@RequirementID
		SELECT CMT.ClientHiringManagerID,CMT.ClientHiringManagerName 
			FROM RequirementHiringManagerTxn RHT WITH(NOLOCK)
				INNER JOIN ClientHiringManagerMaster CMT WITH(NOLOCK)
					ON CMT.ClientHiringManagerID=RHT.ClientHiringManagerID
				INNER JOIN RequirementMaster RM WITH(NOLOCK)
					ON RM.RequirementID=RHT.RequirementID
				WHERE RHT.RequirementID=@RequirementID
				 and rm.ClientID=cmt.ClientID
				-- AND CMT.IsActive = 1
    
  END TRY
  BEGIN CATCH
    EXEC uspErrorHandling
  END CATCH;
END

GO

