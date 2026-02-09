
CREATE PROCEDURE [Usp_SC_GetAll_AgeGroupSupportMaster]
-- =============================================
-- Author		: Apeksha Patel
-- Create date	: 22-Nov-2019
-- Description	: Get All Record of dbo.AgeGroupSupportMaster
--Parameters	: Exec Usp_SC_GetAll_AgeGroupSupportMaster
-- =============================================
@IsActive BIT = 0
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;
             SELECT AGM.AgeGroupSupportID,
                    AGM.[Description],
                    AGM.CreatedDate,
                    AGM.ModifiedDate,
                    ISNULL(AGM.ModifiedDate, AGM.CreatedDate) AS CreatedOrModifiedTime,
                    UM.DisplayUserName AS CreatedOrModifiedByName,
                    COUNT(0) OVER() AS TotalCount,
                    AGM.IsActive,
					CASE
                        WHEN AGM.IsActive = 1
                        THEN 'Active'
                        ELSE 'Inactive'
                    END AS ActiveStatus
             FROM AgeGroupSupportMaster AGM WITH (NOLOCK)
                  LEFT JOIN UserMaster UM WITH (NOLOCK) ON UM.UserID = ISNULL(AGM.ModifiedBy, AGM.CreatedBy)
				  WHERE ((@IsActive  = 0  and  1=1) or (@IsActive  >  0  and   AGM.IsActive = 1))
         END TRY
         BEGIN CATCH
             EXEC dbo.Usperrorhandling;
         END CATCH;
     END;

GO

