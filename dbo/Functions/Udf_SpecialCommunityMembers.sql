CREATE FUNCTION [dbo].[Udf_SpecialCommunityMembers]
/*
    Created By : Sandip Patel.
    Created date : 11 jun  2020
    Description : For Hiring manager should given a list, how's created any request , it should be make auto approve status.
    Select dbo.[Udf_SpecialCommunityMembers]('sda') 
*/
(@Email VARCHAR(400)=''
,@ClientID INT = 0
)
RETURNS INT
AS
     BEGIN
         DECLARE @IsAutoApproveByTestMember INT= 0;
         IF EXISTS(
             SELECT 1
             FROM CommunityMemberMaster CM WITH (NOLOCK)
             WHERE CM.Email = @Email and Cm.Email in ('nish@rangam.com','gerald@rangam.com', 'kapilkumar@rangam.com', 'chiragmankani@rangam.com','hr@ss.com')

         )
	    OR EXISTS(
		  Select 1 from ClientMaster CM WITH(NOLOCK) WHERE CM.ClientID = @ClientID and CM.ClientID  = 2
	    )
             BEGIN
                 SET @IsAutoApproveByTestMember = 1;
             END;
         ELSE
             BEGIN
                 SET @IsAutoApproveByTestMember = 0;
             END;
         RETURN @IsAutoApproveByTestMember;
     END;

GO

