

CREATE PROCEDURE [Beta_usp_IsExist_SmartUserRankOnRequirement]
/*
	Author		:	Haresh
	Created ON.	:	14-Oct-2019
	Description :	Check is smart user record exists SmartUserRankOnRequirement
*/
@RequirementID INT
AS

BEGIN
  BEGIN TRY
	SET NOCOUNT ON
		
		SELECT DISTINCT SR.RequirementID,CASE WHEN DATEDIFF(DAY,SR.ModifiedDate,GETDATE()) >15 THEN 1 ELSE 0 END AS Updates
		FROM RequirementMaster RM WITH(NOLOCK)
		LEFT JOIN SmartUserRankOnRequirement SR WITH(NOLOCK) 
			ON SR.RequirementID=RM.RequirementID
		WHERE RM.RequirementID=@RequirementID

  END TRY
  BEGIN CATCH
    EXEC uspErrorHandling
  END CATCH;
END

GO

