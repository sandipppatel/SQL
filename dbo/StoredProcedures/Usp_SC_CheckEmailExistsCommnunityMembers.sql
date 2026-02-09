
CREATE PROCEDURE [Usp_SC_CheckEmailExistsCommnunityMembers] 
-- =============================================
-- Author		:Vishakha Thorave
-- Create date	:11 March 2022
-- Description	:Chech email exist in commnunity members
-- EXEC   Usp_SC_CheckEmailExistsCommnunityMembers 'armentor@rangam.com'

-- Updated By Aravindhan On 26-Jun : NOT exists changes
-- =============================================
-- Add the parameters for the stored procedure here
@Email VARCHAR(250) = NULL
AS
     BEGIN
         -- SET NOCOUNT ON added to prevent extra result sets from
         -- interfering with SELECT statements.
         SET NOCOUNT ON;             
                 
                 BEGIN
                 IF  EXISTS
                 (
                     SELECT 1
                     FROM CommunityMemberMaster WITH (NOLOCK)
                     WHERE Email = @Email
                 )                   
                     BEGIN
                         SELECT 1;
                     END;					 
                 ELSE
                     BEGIN
                         SELECT 0;
                     END;
             END;
                                                       
           
     END

GO

