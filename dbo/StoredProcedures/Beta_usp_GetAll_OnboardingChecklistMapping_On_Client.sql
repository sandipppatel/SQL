
CREATE PROCEDURE [Beta_usp_GetAll_OnboardingChecklistMapping_On_Client]
-- =============================================
-- Author:		Haresh Kyada
-- Create date:	06/22/2021
-- =============================================
-- Add the parameters for the stored procedure here
@CompanyID tinyint=1
,@PageNo INT = 1
,@PageSize INT = 0
,@ClientID INT = 0
AS
     BEGIN         
        SET NOCOUNT ON;
        BEGIN TRY
		
		IF (@PageSize = 0)
		BEGIN
			SELECT @PageSize = 20
		END

		DECLARE @firstRecord INT

		SET @firstRecord = (@pageNo - 1) * @pageSize


			SELECT OnboardingCheckListClientMappingTxnID,
                 OC.OnboardingCheckListName,
                 OC.OnboardingCheckListMasterID,
                 DM.DepartmentName
				 ,DM.DepartmentID
                 ,V.BaseAddress,
                 C.ClientName,
                 UM.DisplayUserName AS CreatedByUserName,
                 Convert(varchar(12),OCM.CreatedDate,101) as CreatedDate,
				 OCM.ZipCodeID,
                 COUNT(0) OVER() AS TotalCount
				 ,OCM.IsActive
              FROM OnboardingCheckListClientMappingTxn OCM WITH (NOLOCK)
              INNER JOIN ClientMaster C WITH (NOLOCK) ON OCM.ClientID = C.ClientID
              INNER JOIN OnboardingCheckListMaster OC WITH (NOLOCK) ON OCM.OnboardingCheckListMasterID = OC.OnboardingCheckListMasterID
              INNER JOIN DepartmentMaster DM WITH (NOLOCK) ON DM.DepartmentID = OCM.DepartmentID
              INNER JOIN Beta_vw_ZipcodeDetail V ON V.ZIPCodeID = OCM.ZIPCodeID
              INNER JOIN UserMaster UM ON OCM.CreatedBy = UM.UserID
              WHERE OCM.ClientID = @ClientID
				AND OC.IsActive = 1
			ORDER BY OCM.ClientID 
			--DESC Offset @firstRecord rows
			--FETCH NEXT @pageSize rows ONLY
         END TRY
         BEGIN CATCH
             EXEC uspErrorHandling;
         END CATCH;
         SET NOCOUNT OFF;
     END;

GO

