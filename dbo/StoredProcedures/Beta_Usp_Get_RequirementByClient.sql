CREATE PROCEDURE [Beta_Usp_Get_RequirementByClient]
-- =============================================
-- Author		: Nehal Thakkar
-- Create date	: 2/3/2022
-- Description	: Get All Record of Requirement By Client
--Parameters	: Exec [Beta_Usp_Get_RequirementByClient] 159
-- =============================================
@ClientID  INT     = 0 
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;
             SELECT RM.RequirementID,
                    RequirementCode,
					SM.StatusName
             FROM [dbo].[RequirementMaster] RM WITH (NOLOCK)
				INNER JOIN [dbo].[RequirementStatusTxn] RST WITH (NOLOCK) ON RM.RequirementID = RST.RequirementID
				INNER JOIN [dbo].[StatusMaster] SM WITH (NOLOCK) ON SM.StatusID = RST.StatusID
		    WHERE ((@ClientId <> 0
                        AND ClientID = @ClientId)
                       OR (@ClientId = 0
                           AND 1 = 1))
             ORDER BY RM.CreatedDate DESC;

         END TRY
         BEGIN CATCH
             EXEC dbo.Usperrorhandling
         END CATCH;
     END;

GO

