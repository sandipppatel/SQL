
CREATE PROCEDURE[Usp_SC_IsCandidateCommnunityMapped] 

-- =============================================
-- Author		:Aravindhan R
-- Create date	:09 May 2023
-- Description	:Check CommnunityMemberId exist in commnunity members
-- EXEC   Usp_SC_IsCandidateCommnunityMapped 'vishakhathorave@rangam.com'
-- Revision history : Included Tallentchannel ID Parameter by Aravindhan on 15-May-2023
-- =============================================
-- Add the parameters for the stored procedure here
@CandidateID INT = 0,
@TalentChannelID INT = 0
AS
     BEGIN
         -- SET NOCOUNT ON added to prevent extra result sets from
         -- interfering with SELECT statements.
         SET NOCOUNT ON;             
                 
                 BEGIN
                 IF NOT EXISTS
                 (
					Select 1
					 from CandidateCommunityMappingTxn  WITH (NOLOCK)
					 Where CandidateID = @CandidateID AND TalentChannelID = @TalentChannelID
                 )                   
                     BEGIN
                         SELECT 0;
                     END;
                 ELSE
                     BEGIN
                         SELECT 2;
                     END;
             END;
                                                       
           
     END

GO

