
CREATE PROCEDURE [Usp_SC_CheckCommunityClientExists] 

@CommunityClientName VARCHAR(250) = NULL,
@Flag  INT          = 1
AS
     BEGIN
         
         SET NOCOUNT ON;
         IF @Flag = 1
             BEGIN
                 IF NOT EXISTS
                 (
                     SELECT 1
                     FROM CommunityClient WITH (NOLOCK)
                     WHERE CommunityClientName = @CommunityClientName
                 )                   
                     BEGIN
                         SELECT 2;
                     END;
                 ELSE
                     BEGIN
                         SELECT 0;
                     END;
             END;
       
     END;

GO

