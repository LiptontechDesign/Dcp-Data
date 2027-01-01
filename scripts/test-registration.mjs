import worker from '../worker/index.js'
import assert from 'node:assert/strict'
const url='https://example.org'
const html=await (await worker.fetch(new Request(url),{})).text()
const script=html.split('<script>')[1].split('</script>')[0]
new Function(script)
const {kenyanMobile,supportedMobile,validID}=new Function(script.slice(script.indexOf('function supportedMobile'),script.indexOf('form.noValidate'))+'return {kenyanMobile,supportedMobile,validID}')()
for(const n of ['0111234567','0111 234 567','111234567','+254111234567','+254 (0) 111-234-567','00254111234567','254111234567','+254 111 234 567'])assert.equal(kenyanMobile(n),'111234567')
for(const n of ['0712 345 678','712345678','+254712345678'])assert.equal(kenyanMobile(n),'712345678')
for(const n of ['0111','00111234567','0211234567','+2547123456789','01112a4567'])assert.equal(kenyanMobile(n),'')
global.fetch=async()=>new Response(null,{status:201})
const submit=async (phone,id_number)=> (await worker.fetch(new Request(url+'/register',{method:'POST',headers:{origin:url,'content-type':'application/json'},body:JSON.stringify({full_name:'Test Person',phone,id_number,consent_confirmed:true,id_status:id_number===null?'No ID yet':'Has ID',adult_confirmed:true,contact_consent:id_number===null})}),{SUPABASE_URL:url,SUPABASE_KEY:'test',REGISTER_SECRET:'test'})).status
for(let prefix=100;prefix<=799;prefix++){
 const n=prefix+'234567'
 const valid=prefix<=108||prefix>=110&&prefix<=121||[124,126,128,130].includes(prefix)||prefix>=135&&prefix<=143||prefix>=700&&![749,767].includes(prefix)
 assert.equal(supportedMobile(n),valid,n)
 assert.equal(await submit('+254'+n,'32819472'),valid?201:400,n)
}
for(const id of ['582713','5827139','58271395','582713952',null])assert.equal(await submit('+254111234567',id),201)
for(const id of ['12345','1234567890','00000000','2222222','582A1395','111234567'])assert.equal(await submit('+254111234567',id),400)
console.log('Mobile normalization, 700 prefix cases, ID checks and no-ID path passed')
