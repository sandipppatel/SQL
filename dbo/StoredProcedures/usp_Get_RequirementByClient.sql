CREATE PROCEDURE [usp_Get_RequirementByClient]
-- =============================================
-- Author		: Shailesh Desai
-- Create date	: 26th Dec 2017
-- Description	: Get All Record of Requirement By Client
--Parameters	: Exec [usp_Get_RequirementByClient] 
-- =============================================
@ClientID  INT     = 0 --,
--@CompanyID TINYINT = 0
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;
             SELECT [RequirementID],
                    [RequirementCode],
				[ClientID]
             FROM [dbo].[RequirementMaster] WITH (NOLOCK)
		   WHERE ((@ClientId <> 0
                        AND ClientID = @ClientId)
                       OR (@ClientId = 0
                           AND 1 = 1))
             ORDER BY RequirementCode;
         END TRY
         BEGIN CATCH
             EXEC dbo.Usperrorhandling
         END CATCH;
     END;

GO

