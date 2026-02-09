





CREATE PROCEDURE [Usp_GetAll_StateWiseCandidate_Maps] 
/*
Author		:	Haresh Kyada
Created ON.	:	31/08/2017
Description :	Candidate count by statewise
Parameter	:	exec [Usp_GetAll_StateWiseCandidate_Maps]
*/
@SourceID int =1
as
BEGIN
  BEGIN TRY
		select zm.Latitude,zm.Longitude,cand.CandidateCnt as CandidateID  from ZIPCodeMaster ZM WITH(NOLOCK)
		inner join (
		select sm.StateID,min(ZIPCodeID)as ZIPCodeID from ZIPCodeMaster zm  WITH(NOLOCK)
			inner join CityMaster cm WITH(NOLOCK) on cm.CityID=zm.CityID
			inner join StateMaster sm WITH(NOLOCK) on sm.StateID=cm.StateID and sm.CountryID<>2
		group by sm.StateID
		) zip on zip.ZIPCodeID=zm.ZIPCodeID
		inner join 
		(
			select count(0) as CandidateCnt,StateID
			from vw_CandidateBasicDetail C
			left join CandidatePortal cp with(nolock) on cp.CandidateID=C.CandidateID
			where StateID is not null  
			and @sourceID=case when cp.PortalNameID=12 then 2 else 1 				
				end
			group by StateID
		
		)cand on cand.StateID=zip.StateID
  END TRY
  BEGIN CATCH
    EXEC uspErrorHandling
  END CATCH;
END

GO

