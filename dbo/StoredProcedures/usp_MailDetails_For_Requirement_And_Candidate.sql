---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
CREATE PROCEDURE [usp_MailDetails_For_Requirement_And_Candidate] 
/*
	Author		:	Haresh 
	Created date:	31-Aug-2014
	Description	:	Requirement Sub Client...
 	Parameters	:	EXEC	 [dbo].[usp_MailDetails_For_Requirement_And_Candidate] 
							@RequirementID  = 115225 ,
							@CandidateID =  1 
*/
(@RequirementID INT = 0,
@CandidateID int=0)
AS

BEGIN
  BEGIN TRY
    SET NOCOUNT ON

    ;with Cand as (select 0 as JoinID,
		CandidateID,CandidateName,Email,CandidateAddress,Home,Fax,Mobile,Work,WorkExt,Relocation,ZIPCodeID,Latitude,Longitude
		from vw_CandidateBasicDetail where CandidateID=@CandidateID
	),Req as (
		select 0 as JoinID, RM.RequirementID,RM.RequirementCode,JM.JobTitleText,CM.ClientName,RM.RequirementDuration
		,RM.RequirementJobDescription
		,RequirementSkills=stuff((select ','+FieldValue
			FROM 
			(
				SELECT   MandatorySkill1, MandatorySkill2, MandatorySkill3,MandatorySkill4
				FROM RequirementSkill where RequirementID=rm.RequirementID
			) MyTable
			UNPIVOT
			(FieldValue FOR FieldCode IN (MandatorySkill1, MandatorySkill2, MandatorySkill3,MandatorySkill4))AS MyUnPivot
			for xml path('')), 1, 1, '')
		from RequirementMaster RM with(nolock) 
			inner join ClientMaster CM with(nolock) 
				on cm.ClientID=rm.ClientID
			left outer join JobTitleMaster JM with(nolock) 
				on JM.JobTitleID=RM.JobTitleID
		where RequirementID=@RequirementID)

	select  
		CandidateID
		,CandidateName
		,Email
		,CandidateAddress
		,Home
		,Fax
		,Mobile
		,Work
		,WorkExt
		,RequirementID
		,RequirementCode
		,JobTitleText
		,ClientName
		,RequirementDuration
		,RequirementJobDescription
		,RequirementSkills

	from Cand c  full join Req r on r.JoinID=c.JoinID

  END TRY
  BEGIN CATCH
    EXEC uspErrorHandling
  END CATCH;
END

GO

