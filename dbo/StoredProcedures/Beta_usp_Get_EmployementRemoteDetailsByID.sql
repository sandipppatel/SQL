CREATE PROCEDURE [Beta_usp_Get_EmployementRemoteDetailsByID]
-- =============================================
-- Author		: Sweta
-- Create date	: 1-4-2020
-- Description	: Get Employment Remote By ID
--Parameters	: Exec Beta_usp_Get_EmployementRemoteDetailsByID
-- =============================================
@EmploymentRemoteDetailsID INT     = 0,
@CompanyID                 TINYINT = 1
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;
             SELECT [EmployeeRemoteDetailsID],
                    [EmploymentOATXNID],
                    CAST(ERD.IsRemote AS INT) AS IsEmployeeffSiteOrOnsite,
                    CAST(RemoteStartDate AS DATE) AS EmployeeOffSiteStartDate,
                    CAST(RemoteEndDate AS DATE) AS EmployeeOffSiteEndDate,
                    CAST(IsEssential AS INT) AS IsEssentialOrNotEssential,
                    CAST(IsRequiredOffSite AS INT) AS IsRequiredOnsiteOrOffsite,
                    IsSymptomsVisible AS IsSymptomsVisible
             FROM EmploymentRemoteDetails ERD WITH (NOLOCK)
             WHERE ERD.EmployeeRemoteDetailsID = @EmploymentRemoteDetailsID
                   AND ERD.CompanyID = @CompanyID
			    Order by CreatedOrModifiedDate DESC
             OPTION(RECOMPILE);
         END TRY
         BEGIN CATCH
             EXEC dbo.Usperrorhandling;
         END CATCH;
     END;

GO

