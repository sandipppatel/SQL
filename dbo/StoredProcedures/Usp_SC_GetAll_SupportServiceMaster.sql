
CREATE PROCEDURE[Usp_SC_GetAll_SupportServiceMaster]
-- ==================================================
-- Author:		Vaibhavi Raval
-- Create date:	10/10/2017
-- Description:	Get support services to bind 
--                  checkboxes for registration of 
--				service provider for sourceabled
-- EXEC Usp_SC_GetAll_SupportServiceMaster '',1
-- ==================================================
-- Add the parameters for the stored procedure here
@Id VARCHAR(MAX) = NULL,
@IsActive BIT = 0
AS
     BEGIN
         -- SET NOCOUNT ON added to prevent extra result sets from
         -- interfering with SELECT statements.
         SET NOCOUNT ON;
         BEGIN TRY
             -- Insert statements for procedure here
             IF(@Id IS NULL
                OR @Id = '')
                 BEGIN
                     SELECT SupportServicesMaster.[SupportSvrID],
                            SupportServicesMaster.[Services],IsActive
                     FROM.[SupportServicesMaster] WITH (NOLOCK)
					  Where ((@IsActive  = 0  and  1=1) or (@IsActive  >  0  and   IsActive = 1))
                 END;
             ELSE
                 BEGIN
                     SELECT SupportServicesMaster.[SupportSvrID],
                            SupportServicesMaster.[Services],IsActive
                     FROM.[SupportServicesMaster] WITH (NOLOCK)
                     WHERE   ((@IsActive  = 0  and  1=1) or (@IsActive  >  0  and   IsActive = 1)) AND
					 SupportServicesMaster.[SupportSvrID] IN
                     (
                         SELECT xx.ID
                         FROM dbo.Udf_SC_Split(@Id, ',') AS xx
                     );
                 END;
         END TRY
         BEGIN CATCH
             EXEC uspErrorHandling;
         END CATCH;
         SET NOCOUNT OFF;
     END;

GO

