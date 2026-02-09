
CREATE PROCEDURE [Usp_SC_GetAll_PopulationSupportMaster]
-- =============================================
-- Author		: DrashtiPatel
-- Create date	: 19th Nov 2019
-- Description	: Get All Record of dbo.PopulationSupportMaster
--Parameters	: Exec Usp_SC_GetAll_PopulationSupportMaster
-- =============================================
@IsActive BIT = 0
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;
             SELECT PSM.PopulationSupportID,
                    PSM.[Description],
                    ISNULL(PSM.ModifiedDate, PSM.CreatedDate) AS ModifiedDate,
                    UM.DisplayUserName AS CreatedOrModifiedByName,
                    COUNT(0) OVER() AS TotalCount,
                    CASE
                        WHEN PSM.IsActive = 1
                        THEN 'Active'
                        ELSE 'InActive'
                    END AS ActiveStatus,
				PSM.IsActive
             FROM PopulationSupportMaster PSM WITH (NOLOCK)
                  LEFT JOIN UserMaster UM WITH (NOLOCK) ON UM.UserID = ISNULL(PSM.ModifiedBy, PSM.CreatedBy)
				  Where ((@IsActive  = 0  and  1=1) or (@IsActive  >  0  and   PSM.IsActive = 1))
             --WHERE PSM.IsActive = 1;
         END TRY
         BEGIN CATCH
             EXEC dbo.Usperrorhandling;
         END CATCH;
     END;

GO

