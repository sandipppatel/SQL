
CREATE PROCEDURE[Usp_SC_IsCommunityExist]
-- =============================================
-- Author:		Vaibhavi Raval
-- Create date:	26/07/2019
-- Description:	Check if community exists from clientid
-- =============================================
-- Add the parameters for the stored procedure here
@ClientID INT          = 0,
@CommName VARCHAR(100) = NULL,
@ClientName Varchar(100)=NULL
AS
     BEGIN
         -- SET NOCOUNT ON added to prevent extra result sets from
         -- interfering with SELECT statements.
         SET NOCOUNT ON;

         -- Insert statements for procedure here
         BEGIN TRY
             IF @ClientID <> 0
                 BEGIN
                     IF EXISTS
                     (
                         SELECT 1
                         FROM CommunityClient WITH (NOLOCK)
                         WHERE ClientID = @ClientID
                     )
                         BEGIN
                             SELECT TOP 1 CommunityClientID
                             FROM CommunityClient WITH (NOLOCK)
                             WHERE ClientID = @ClientID
                             ORDER BY 1 DESC;
                         END;
                     ELSE
                         BEGIN
                             SELECT 0;
                         END;
                 END;

			ELSE IF @ClientName IS NOT NULL OR @ClientName<>''
				BEGIN
					IF EXISTS (
					SELECT 1 FROM 
					ClientMaster WITH (NOLOCK)
					WHERE ClientName=LTRIM(RTRIM(REPLACE(@ClientName,' ','')))
					)
					BEGIN
					SELECT TOP 1 ClientID 
					FROM ClientMaster WITH (NOLOCK)
					WHERE ClientName=LTRIM(RTRIM(REPLACE(@ClientName,' ','')))
					ORDER BY 1 DESC;
					END
					ELSE
						BEGIN 
							SELECT -1;
						END
				END	


             ELSE 
                 BEGIN
                     IF EXISTS
                     (
                         SELECT 1
                         FROM CommunityClient WITH (NOLOCK)
                         WHERE CommunityClientName = @CommName
                     )
                         BEGIN
                             SELECT TOP 1 CommunityClientID
                             FROM CommunityClient WITH (NOLOCK)
                             WHERE CommunityClientName = @CommName
                             ORDER BY 1 DESC;
                         END;
                     ELSE
                         BEGIN
                             SELECT 0;
                         END;
                 END;
         END TRY
         BEGIN CATCH
             SELECT 0;
             EXEC uspErrorHandling;
         END CATCH;
         SET NOCOUNT OFF;
     END;

GO

