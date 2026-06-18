


CREATE view [dw].[base_Betalplanrad_View] as 
select
   *
   ,Writable = 
				case 
					when
						BetalplanRadID in (1,2) or BetalplanRadID > 50
					then
						1
					else
						null
				end
from
    dw.base_BetalplanRad


