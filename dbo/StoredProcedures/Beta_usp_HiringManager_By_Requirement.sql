




---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
CREATE PROCEDURE [Beta_usp_HiringManager_By_Requirement] 
--Author		:	Haresh 
--Created date:	31-Aug-2014
--Description	:	Requirement Hirring Manager dtl...
--Parameters	:	EXEC	 [dbo].[Usp_HiringManager_By_Requirement] @RequirementID  = 1
@RequirementID INT = 0
,@CompanyID TINYINT=0
AS

BEGIN
  BEGIN TRY
	 SET NOCOUNT ON
		
		--Commented On 29 JULY 2019 For Show All Hiring Manager AT Interview level
		--SELECT CMT.ClientHiringManagerID,CMT.ClientHiringManagerName 
		--	FROM RequirementHiringManagerTxn RHT WITH(NOLOCK)
		--		INNER JOIN ClientHiringManagerMaster CMT WITH(NOLOCK)
		--			ON CMT.ClientHiringManagerID=RHT.ClientHiringManagerID
		--		INNER JOIN RequirementMaster RM WITH(NOLOCK)
		--			ON RM.RequirementID=RHT.RequirementID
		--		WHERE RHT.RequirementID=@RequirementID
		--		 AND rm.ClientID=cmt.ClientID
		--		 AND CMT.IsActive = 1
		--		 AND CMT.CompanyID=@CompanyID

		SELECT CMT.ClientHiringManagerID,CMT.ClientHiringManagerName 
			FROM ClientHiringManagerMaster CMT WITH(NOLOCK)
				INNER JOIN RequirementMaster RM WITH(NOLOCK)
					ON RM.ClientID=CMt.ClientID
				WHERE RM.RequirementID = @RequirementID
				 AND rm.ClientID = cmt.ClientID
				 AND CMT.IsActive = 1
				 AND CMT.CompanyID = @CompanyID
    
  END TRY
  BEGIN CATCH
    EXEC uspErrorHandling
  END CATCH;
END

GO

