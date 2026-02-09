
  
CREATE PROCEDURE [Usp_SC_GetAll_PositionGroupMaster]  
-- =============================================  
-- Author  : Vaibhavi Raval  
-- Create date : 30 Jan 2020  
-- Description : Get All records from Position group master  
--Parameters : Exec [Usp_GetAll_PositionGroupMaster] 1  
-- =============================================  
--Recreated by Ravisha in SourcePros as [Usp_SC_GetAll_PositionGroupMaster]
-- =============================================  
@Flag INT = 0  
AS  
     BEGIN  
         SET NOCOUNT ON;  
         BEGIN TRY  
             SELECT PGM.PositionGroupMasterID,  
                    PGM.[PositionGroupName],  
                    PGM.CreatedDate,  
                    PGM.ModifiedDate,  
                    ISNULL(PGM.ModifiedDate, PGM.CreatedDate) AS CreatedOrModifiedTime,  
                    UM.DisplayUserName AS CreatedOrModifiedByName,  
                    COUNT(0) OVER() AS TotalCount,  
                    CASE  
                        WHEN PGM.IsActive = 1  
                        THEN 'Active'  
                        ELSE 'Inactive'  
                    END AS ActiveStatus,  
                    PGM.IsActive  
             FROM PositionGroupMaster PGM WITH (NOLOCK)  
                  LEFT JOIN UserMaster UM WITH (NOLOCK) ON UM.UserID = ISNULL(PGM.ModifiedBy, PGM.CreatedBy)  
             WHERE(@Flag = 0  
                   AND 1 = 1)  
                  OR (@Flag <> 0  
                      AND PGM.IsActive = 1);  
         END TRY  
         BEGIN CATCH  
             EXEC dbo.uspErrorHandling;  
         END CATCH;  
         SET NOCOUNT OFF;  
     END;

GO

